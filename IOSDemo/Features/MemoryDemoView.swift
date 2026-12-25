//
//  MemoryDemoView.swift
//  对应第 26 篇：ARC、引用循环与 weak delegate
//

import SwiftUI

private protocol ChildDelegate: AnyObject {
    func childDidFire()
}

/// 强引用 delegate：会和 Parent 形成引用循环
private final class RetainingChild {
    var delegate: ChildDelegate?
    func fire() { delegate?.childDidFire() }
    deinit { print("RetainingChild deallocated") }
}

/// weak delegate：打破循环
private final class WeakChild {
    weak var delegate: ChildDelegate?
    func fire() { delegate?.childDidFire() }
    deinit { print("WeakChild deallocated") }
}

private final class DemoParent: ChildDelegate {
    var retainingChild: RetainingChild?
    var weakChild: WeakChild?

    func childDidFire() {}

    deinit {
        MemoryDemoStats.parentDeallocCount += 1
    }
}

private enum MemoryDemoStats {
    static var parentDeallocCount = 0
}

struct MemoryDemoView: View {
    @State private var result = "点按钮分别创建 strong / weak 版本的父子对象"

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: AppTheme.spacingM) {
                Text("引用循环对照").font(.headline)
                Text("Parent 持有 Child，Child 的 delegate 指回 Parent。\nstrong 版本互相抓住不放；weak 版本退出作用域即释放。")
                    .font(.caption)
                    .foregroundStyle(.secondary)

                HStack {
                    Button("strong 版本") {
                        let before = MemoryDemoStats.parentDeallocCount
                        do {
                            let parent = DemoParent()
                            parent.retainingChild = RetainingChild()
                            parent.retainingChild?.delegate = parent
                            parent.retainingChild?.fire()
                        }
                        let released = MemoryDemoStats.parentDeallocCount - before
                        result = "strong 版本退出作用域后释放了 \(released) 个 Parent（正常应为 0：泄漏）"
                    }
                    .buttonStyle(.bordered)

                    Button("weak 版本") {
                        let before = MemoryDemoStats.parentDeallocCount
                        do {
                            let parent = DemoParent()
                            parent.weakChild = WeakChild()
                            parent.weakChild?.delegate = parent
                            parent.weakChild?.fire()
                        }
                        let released = MemoryDemoStats.parentDeallocCount - before
                        result = "weak 版本退出作用域后释放了 \(released) 个 Parent（正常应为 1）"
                    }
                    .buttonStyle(.borderedProminent)
                }

                Text(result)
                    .font(.caption)
                    .foregroundStyle(.secondary)

                Divider()

                Text("排查手段").font(.headline)
                Text("1. 在可疑类 deinit 打点\n2. Xcode Debug Memory Graph 查看闭环引用\n3. Instruments Leaks / Allocations 看反复进出后的内存趋势\n\n注意：Timer 的 block 版本被 RunLoop 强持有，除了 [weak self] 还要在适当时机 invalidate()。")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            .padding()
        }
        .navigationTitle("内存管理")
    }
}
