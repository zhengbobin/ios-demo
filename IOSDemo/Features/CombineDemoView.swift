//
//  CombineDemoView.swift
//  对应第 17 篇：debounce + removeDuplicates + map + switchToLatest 搜索防抖
//

import SwiftUI
import Combine

@MainActor
final class CombineDemoViewModel: ObservableObject {
    @Published var keyword: String = ""
    @Published private(set) var results: [String] = []
    @Published private(set) var requestCount = 0
    @Published private(set) var lastAction = "输入关键词试试防抖"

    private var cancellables = Set<AnyCancellable>()

    init() {
        $keyword
            .debounce(for: .milliseconds(300), scheduler: RunLoop.main)
            .removeDuplicates()
            .map { keyword -> AnyPublisher<[String], Never> in
                let trimmed = keyword.trimmingCharacters(in: .whitespacesAndNewlines)
                guard !trimmed.isEmpty else {
                    return Just([]).eraseToAnyPublisher()
                }
                return Self.mockSearch(trimmed)
                    .handleEvents(receiveSubscription: { [weak self] _ in
                        Task { @MainActor in
                            self?.requestCount += 1
                            self?.lastAction = "发起搜索：\(trimmed)（累计 \(self?.requestCount ?? 0) 次）"
                        }
                    })
                    .eraseToAnyPublisher()
            }
            .switchToLatest()   // 新词到达时取消上一次搜索，避免旧结果覆盖新结果
            .receive(on: DispatchQueue.main)
            .sink { [weak self] items in
                self?.results = items
            }
            .store(in: &cancellables)
    }

    /// 纯静态函数，模拟一次 0.5 秒的异步搜索
    private static func mockSearch(_ keyword: String) -> AnyPublisher<[String], Never> {
        Future { promise in
            DispatchQueue.global().asyncAfter(deadline: .now() + 0.5) {
                let matches = ["SwiftUI", "Swift Concurrency", "Combine", "UIKit"]
                    .filter { $0.localizedCaseInsensitiveContains(keyword) }
                promise(.success(matches))
            }
        }
        .eraseToAnyPublisher()
    }
}

struct CombineDemoView: View {
    @StateObject private var vm = CombineDemoViewModel()

    var body: some View {
        List {
            Section("搜索框（停顿 300ms 才发请求）") {
                TextField("试试输入 Swift、UI 或 Combine", text: $vm.keyword)
                    .textFieldStyle(.roundedBorder)
                    .autocorrectionDisabled()
                Text(vm.lastAction)
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }

            Section("搜索结果") {
                if vm.results.isEmpty {
                    Text("暂无匹配").foregroundStyle(.secondary)
                } else {
                    ForEach(vm.results, id: \.self) { Text($0) }
                }
            }
        }
        .navigationTitle("Combine 防抖")
    }
}
