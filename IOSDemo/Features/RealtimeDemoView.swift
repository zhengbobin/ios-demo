//
//  RealtimeDemoView.swift
//  对应第 33 篇：URLSessionWebSocketTask 收发、心跳、退避重连与 MQTT 工程要点
//

import SwiftUI
import Foundation

@MainActor
final class WebSocketDemoClient: NSObject, ObservableObject {
    @Published var status = "未连接"
    @Published var log: [String] = []
    @Published var isConnected = false

    private var task: URLSessionWebSocketTask?
    private var heartbeatTask: Task<Void, Never>?
    private var session: URLSession?
    private var retryCount = 0
    private var endpoint: URL?

    func connect(to url: URL) {
        endpoint = url
        retryCount = 0
        open()
    }

    private func open() {
        guard let endpoint else { return }
        let session = URLSession(configuration: .default, delegate: self, delegateQueue: nil)
        self.session = session
        let task = session.webSocketTask(with: endpoint)
        self.task = task
        task.resume()
        status = "连接中..."
        append("开始连接 \(endpoint.absoluteString)")
        receiveLoop()
        startHeartbeat()
    }

    /// URLSessionWebSocketTask 不会自动循环收消息，每收到一条要再调用一次 receive
    private func receiveLoop() {
        task?.receive { [weak self] result in
            Task { @MainActor in
                guard let self else { return }
                switch result {
                case .success(let message):
                    switch message {
                    case .string(let text): self.append("收到文本: \(text)")
                    case .data(let data): self.append("收到二进制: \(data.count) bytes")
                    @unknown default: break
                    }
                    self.receiveLoop()
                case .failure(let error):
                    self.append("接收中断: \(error.localizedDescription)")
                    self.isConnected = false
                    self.scheduleReconnect()
                }
            }
        }
    }

    func send(_ text: String) async {
        guard let task else { return }
        do {
            try await task.send(.string(text))
            append("已发送: \(text)")
        } catch {
            append("发送失败: \(error.localizedDescription)")
        }
    }

    private func startHeartbeat() {
        heartbeatTask?.cancel()
        // 每 25 秒 ping 一次，收不到 pong 就主动断开，避免 TCP 半开连接"假在线"
        heartbeatTask = Task { [weak self] in
            while !Task.isCancelled {
                try? await Task.sleep(nanoseconds: 25 * 1_000_000_000)
                guard let self, let task = self.task else { return }
                let failed: Bool = await withCheckedContinuation { continuation in
                    task.sendPing { error in
                        continuation.resume(returning: error != nil)
                    }
                }
                if failed {
                    self.append("心跳超时，主动断开")
                    task.cancel(with: .goingAway, reason: nil)
                }
            }
        }
    }

    private func scheduleReconnect() {
        heartbeatTask?.cancel()
        guard endpoint != nil else { return }
        let delay = Double.random(in: 1...2) * BackoffCalculator.delay(retry: retryCount)
        retryCount += 1
        append(String(format: "%.1f 秒后尝试第 %d 次重连", delay, retryCount))
        Task { [weak self] in
            try? await Task.sleep(nanoseconds: UInt64(delay * 1_000_000_000))
            guard let self, self.isConnected == false else { return }
            self.open()
        }
    }

    func disconnect() {
        heartbeatTask?.cancel()
        task?.cancel(with: .normalClosure, reason: nil)
        task = nil
        session?.invalidateAndCancel()
        isConnected = false
        status = "已断开"
        append("主动断开连接")
    }

    private func append(_ line: String) {
        let formatter = DateFormatter()
        formatter.dateFormat = "HH:mm:ss"
        log.insert("[\(formatter.string(from: Date()))] \(line)", at: 0)
        if log.count > 30 { log.removeLast() }
    }
}

extension WebSocketDemoClient: URLSessionWebSocketDelegate {
    nonisolated func urlSession(
        _ session: URLSession,
        webSocketTask: URLSessionWebSocketTask,
        didOpenWithProtocol protocol: String?
    ) {
        Task { @MainActor in
            self.isConnected = true
            self.retryCount = 0
            self.status = "已连接"
            self.append("握手成功，协议: \(`protocol` ?? "无")")
        }
    }

    nonisolated func urlSession(
        _ session: URLSession,
        webSocketTask: URLSessionWebSocketTask,
        didCloseWith closeCode: URLSessionWebSocketTask.CloseCode,
        reason: Data?
    ) {
        Task { @MainActor in
            self.isConnected = false
            self.status = "连接已关闭（code \(closeCode.rawValue)）"
            self.append("服务端关闭连接")
        }
    }
}

struct RealtimeDemoView: View {
    @StateObject private var client = WebSocketDemoClient()
    @State private var endpoint = "wss://echo.websocket.events"
    @State private var draft = "hello websocket"

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                Group {
                    Text("WebSocket 演示").font(.headline)
                    TextField("wss:// 地址", text: $endpoint)
                        .textFieldStyle(.roundedBorder)
                        .autocorrectionDisabled()
                        .textInputAutocapitalization(.never)
                    Text("状态：\(client.status)").font(.subheadline).foregroundStyle(.secondary)

                    HStack {
                        Button("连接") { if let url = URL(string: endpoint) { client.connect(to: url) } }
                        Button("断开") { client.disconnect() }
                    }
                    .buttonStyle(.borderedProminent)
                }

                Group {
                    HStack {
                        TextField("发送文本", text: $draft)
                            .textFieldStyle(.roundedBorder)
                        Button("发送") {
                            Task { await client.send(draft) }
                        }
                        .disabled(!client.isConnected)
                    }
                }

                Group {
                    Text("指数退避 + 抖动（前 6 次）").font(.headline)
                    ForEach(BackoffCalculator.previewSequence(), id: \.self) { line in
                        Text(line).font(.footnote).foregroundStyle(.secondary)
                    }
                    Text("MQTT 场景：固定 clientID + cleanSession=false 才能收到离线消息，配合 KeepAlive/LWT")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }

                Group {
                    Text("日志").font(.headline)
                    ForEach(Array(client.log.enumerated()), id: \.offset) { _, line in
                        Text(line)
                            .font(.caption.monospaced())
                            .frame(maxWidth: .infinity, alignment: .leading)
                    }
                }
            }
            .padding()
        }
        .navigationTitle("实时通信")
        .onDisappear { client.disconnect() }
    }
}
