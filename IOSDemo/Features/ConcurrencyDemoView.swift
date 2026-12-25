//
//  ConcurrencyDemoView.swift
//  对应第 15、16 篇：async let、actor 隔离、TaskGroup、AsyncStream 与取消
//

import SwiftUI

/// actor 把可变状态隔离在内部，外部访问必须 await，天然避免数据竞争
actor DemoCounter {
    private var value = 0

    func increment() {
        value += 1
    }

    func current() -> Int {
        value
    }
}

@MainActor
final class ConcurrencyDemoViewModel: ObservableObject {
    @Published private(set) var log: [String] = []
    @Published private(set) var streamEvents: [String] = []
    private var streamTask: Task<Void, Never>?
    private var continuation: AsyncStream<String>.Continuation?

    private func append(_ line: String) {
        log.insert(line, at: 0)
        if log.count > 12 { log.removeLast() }
    }

    /// async let 并发发起两项模拟任务，任一项抛错时另一项自动取消
    func runAsyncLet() async {
        append("async let 开始")
        do {
            async let first = simulatedFetch("A", delay: 150_000_000)
            async let second = simulatedFetch("B", delay: 250_000_000)
            let results = try await [first, second]
            append("并发完成：\(results.joined(separator: ", "))")
        } catch {
            append("并发失败：\(error.localizedDescription)")
        }
    }

    /// actor 计数：多个并发任务同时累加，不会丢更新
    func runActor() async {
        let counter = DemoCounter()
        await withTaskGroup(of: Void.self) { group in
            for _ in 0..<50 {
                group.addTask { await counter.increment() }
            }
        }
        let total = await counter.current()
        append("actor 累加 50 次结果：\(total)")
    }

    /// TaskGroup 限流：最多同时跑 3 个任务
    func runLimitedGroup() async {
        let ids = Array(1...9)
        var index = 0
        let limit = 3
        var results: [String] = []
        do {
            try await withThrowingTaskGroup(of: String.self) { group in
                while index < min(limit, ids.count) {
                    let id = ids[index]
                    group.addTask { try await self.simulatedFetch("任务\(id)", delay: 120_000_000) }
                    index += 1
                }
                for try await value in group {
                    results.append(value)
                    guard index < ids.count else { continue }
                    let id = ids[index]
                    index += 1
                    group.addTask { try await self.simulatedFetch("任务\(id)", delay: 120_000_000) }
                }
            }
            append("限流完成：\(results.count) 个任务")
        } catch {
            append("限流失败：\(error.localizedDescription)")
        }
    }

    /// AsyncStream 桥接回调式事件，onTermination 负责清理监听
    func startStream() {
        stopStream()
        streamEvents = []
        let stream = AsyncStream<String>(bufferingPolicy: .bufferingNewest(1)) { continuation in
            self.continuation = continuation
            continuation.yield("流已启动")
            continuation.onTermination = { @Sendable _ in
                print("AsyncStream 已终止，监听已清理")
            }
        }
        streamTask = Task { [weak self] in
            guard let self else { return }
            for await event in stream {
                self.streamEvents.insert(event, at: 0)
                if self.streamEvents.count > 5 { self.streamEvents.removeLast() }
            }
        }
    }

    func pushStreamEvent() {
        continuation?.yield("事件 \(Int.random(in: 100...999))")
    }

    func stopStream() {
        continuation?.finish()
        continuation = nil
        streamTask?.cancel()
        streamTask = nil
    }

    private func simulatedFetch(_ label: String, delay: UInt64) async throws -> String {
        try await Task.sleep(nanoseconds: delay)
        return label
    }
}

struct ConcurrencyDemoView: View {
    @StateObject private var vm = ConcurrencyDemoViewModel()

    var body: some View {
        List {
            Section("结构化并发") {
                Button("async let 并发请求") {
                    Task { await vm.runAsyncLet() }
                }
                Button("actor 并发累加") {
                    Task { await vm.runActor() }
                }
                Button("TaskGroup 限流（最多 3 个）") {
                    Task { await vm.runLimitedGroup() }
                }
            }

            Section("AsyncStream 事件流") {
                Button("启动事件流") { vm.startStream() }
                Button("送入一个事件") { vm.pushStreamEvent() }
                Button("结束并清理", role: .destructive) { vm.stopStream() }
                ForEach(vm.streamEvents, id: \.self) { Text($0).font(.caption) }
            }

            Section("执行日志") {
                ForEach(vm.log, id: \.self) { Text($0).font(.footnote) }
                if vm.log.isEmpty { Text("点击上方按钮查看结果").foregroundStyle(.secondary) }
            }
        }
        .navigationTitle("并发与异步序列")
        .onDisappear { vm.stopStream() }
    }
}
