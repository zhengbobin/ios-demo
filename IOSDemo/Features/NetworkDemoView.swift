//
//  NetworkDemoView.swift
//  对应第 11、12 篇：async/await 请求、错误分类、任务取消、Token 刷新
//

import SwiftUI

/// 用引用类型记录刷新次数，避开 actor 转义闭包捕获局部 var 的并发检查
private final class RefreshCounter: @unchecked Sendable {
    var value = 0
}

@MainActor
final class NetworkDemoViewModel: ObservableObject {
    @Published private(set) var items: [TodoItem] = []
    @Published private(set) var status = "尚未发起请求"
    @Published var scenario = "todos"
    private var task: Task<Void, Never>?

    private func makeClient() -> APIClient {
        // 用局部配置挂载 Mock 协议，不干扰 App 里其他网络请求
        let config = URLSessionConfiguration.ephemeral
        config.protocolClasses = [DemoMockProtocol.self]
        return APIClient(configuration: config)
    }

    func load() {
        task?.cancel()
        status = "请求中..."
        task = Task { [weak self] in
            guard let self else { return }
            do {
                let todos: [TodoItem] = try await self.makeClient().send(self.scenario)
                self.items = todos
                self.status = "成功解析 \(todos.count) 条数据"
            } catch let error as APIError {
                self.items = []
                self.status = "错误：\(error.localizedDescription)"
            } catch {
                self.items = []
                self.status = "未知错误：\(error.localizedDescription)"
            }
        }
    }

    func cancel() {
        task?.cancel()
        status = "已手动取消"
    }

    /// 演示第 12 篇的 actor 单飞刷新：连续调用只会真正刷新一次
    func demonstrateTokenRefresh() async {
        let counter = RefreshCounter()
        let refresher = TokenRefresher {
            counter.value += 1
            try await Task.sleep(nanoseconds: 100_000_000)
            return "token-\(counter.value)"
        }
        async let a = refresher.validToken()
        async let b = refresher.validToken()
        async let c = refresher.validToken()
        do {
            _ = try await (a, b, c)
            status = "3 个并发请求合并为 \(counter.value) 次刷新"
        } catch {
            status = "刷新失败：\(error.localizedDescription)"
        }
    }
}

struct NetworkDemoView: View {
    @StateObject private var vm = NetworkDemoViewModel()

    var body: some View {
        List {
            Section("请求场景（本地打桩，无需联网）") {
                Picker("响应类型", selection: $vm.scenario) {
                    Text("正常 JSON").tag("todos")
                    Text("500 错误（自动重试一次）").tag("failure")
                    Text("非法 JSON").tag("badjson")
                }
                Button("发起请求") { vm.load() }
                Button("取消当前任务", role: .destructive) { vm.cancel() }
                Button("演示并发 Token 刷新") {
                    Task { await vm.demonstrateTokenRefresh() }
                }
            }

            Section("当前状态") {
                Text(vm.status)
                    .font(.footnote)
                    .foregroundStyle(.secondary)
            }

            Section("解析结果") {
                if vm.items.isEmpty {
                    Text("暂无数据").foregroundStyle(.secondary)
                } else {
                    ForEach(vm.items) { item in
                        HStack {
                            Image(systemName: item.completed ? "checkmark.circle.fill" : "circle")
                                .foregroundStyle(item.completed ? .green : .secondary)
                            Text(item.title)
                        }
                    }
                }
            }
        }
        .navigationTitle("网络层")
    }
}
