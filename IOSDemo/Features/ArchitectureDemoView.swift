//
//  ArchitectureDemoView.swift
//  对应第 21、22、28 篇：MVVM、依赖注入与环境注入
//

import SwiftUI

/// 第 22 篇：通过 EnvironmentKey 把服务注入视图树，深层子视图无需层层传参
private struct PriceCalculatorKey: EnvironmentKey {
    // 默认值必须无害：这里用纯计算对象，不触发任何网络或磁盘访问
    static let defaultValue: PriceCalculator = PriceCalculator()
}

extension EnvironmentValues {
    var priceCalculator: PriceCalculator {
        get { self[PriceCalculatorKey.self] }
        set { self[PriceCalculatorKey.self] = newValue }
    }
}

struct ArchitectureDemoView: View {
    // 谁创建谁用 @StateObject；依赖通过构造函数传入，测试可替换为 Stub
    @StateObject private var vm = CounterViewModel(
        repository: AppContainer.shared.counterRepository
    )
    @Environment(\.priceCalculator) private var calculator

    @State private var discountText = "0.2"
    @State private var priceResult = ""

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: AppTheme.spacingM) {
                Group {
                    Text("MVVM · 状态与业务分离").font(.headline)
                    Text("当前值：\(vm.value)")
                        .font(.system(size: 34, weight: .bold))
                    Text(vm.statusText)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                    HStack {
                        Button("+1 并保存") { Task { await vm.increment() } }
                            .buttonStyle(.borderedProminent)
                        Button("重新读取") { Task { await vm.load() } }
                            .buttonStyle(.bordered)
                    }
                }

                Divider()

                Group {
                    Text("环境注入 · 纯业务逻辑可测").font(.headline)
                    HStack {
                        TextField("折扣 0~1", text: $discountText)
                            .textFieldStyle(.roundedBorder)
                            .keyboardType(.decimalPad)
                        Button("计算") {
                            let d = Double(discountText) ?? -1
                            do {
                                let p = try calculator.price(base: 100, discount: d)
                                priceResult = String(format: "原价 100，折后 %.2f", p)
                            } catch {
                                priceResult = "折扣需在 0~1 之间"
                            }
                        }
                        .buttonStyle(.bordered)
                    }
                    Text(priceResult)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            }
            .padding()
        }
        .navigationTitle("架构与依赖注入")
        .task { await vm.load() }
    }
}
