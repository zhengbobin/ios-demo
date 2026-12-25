//
//  DependencyContainer.swift
//  对应第 21、22、28 篇：协议抽象、依赖注入与可测试的 Stub
//

import Foundation

/// 第 21 篇：上层只依赖协议，不关心数据来自网络还是内存
protocol CounterRepository {
    func load() async -> Int
    func save(_ value: Int) async
}

/// 真实实现：用 UserDefaults 持久化
final class UserDefaultsCounterRepository: CounterRepository {
    private let key = "demo.counter.value"

    func load() async -> Int {
        UserDefaults.standard.integer(forKey: key)
    }

    func save(_ value: Int) async {
        UserDefaults.standard.set(value, forKey: key)
    }
}

/// 测试替身：不碰磁盘，并记录调用次数，方便断言
final class StubCounterRepository: CounterRepository {
    var value: Int
    private(set) var saveCallCount = 0

    init(value: Int = 0) { self.value = value }

    func load() async -> Int { value }

    func save(_ new: Int) async {
        value = new
        saveCallCount += 1
    }
}

/// 第 22 篇：轻量容器，集中组装依赖关系
/// 注意：容器只负责组装，不提供全局可变单例；测试时直接给 ViewModel 传 Stub
final class AppContainer {
    static let shared = AppContainer()
    private init() {}

    lazy var counterRepository: any CounterRepository = UserDefaultsCounterRepository()
    lazy var priceCalculator = PriceCalculator()
}

/// 第 28 篇：被测的纯业务逻辑，不依赖 UI 与系统时间
struct PriceCalculator {
    enum CalculationError: Error, Equatable {
        case invalidDiscount
    }

    func price(base: Double, discount: Double) throws -> Double {
        guard discount >= 0, discount <= 1 else {
            throw CalculationError.invalidDiscount
        }
        return base * (1 - discount)
    }
}

/// 第 21 篇：SwiftUI 下的 MVVM —— @MainActor 保证状态更新在主线程
@MainActor
final class CounterViewModel: ObservableObject {
    @Published private(set) var value: Int = 0
    @Published var statusText = ""

    private let repository: any CounterRepository

    init(repository: any CounterRepository) {
        self.repository = repository
    }

    func load() async {
        value = await repository.load()
        statusText = "已从仓库读取：\(value)"
    }

    func increment() async {
        value += 1
        await repository.save(value)
        statusText = "已保存 \(value)（仓库写入 \(saveCount) 次）"
    }

    /// 仅用于演示：真实项目不需要暴露这个属性
    var saveCount: Int {
        (repository as? StubCounterRepository)?.saveCallCount ?? 0
    }
}
