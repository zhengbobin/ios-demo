//
//  PerformanceDemoView.swift
//  对应第 25 篇：OSSignposter 区间标记与列表懒加载
//

import SwiftUI
import os

/// iOS 14+ 的 OSSignposter：把业务阶段标到 Instruments 的 os_signposts 时间线上
final class LaunchTracer {
    private let signposter = OSSignposter(
        subsystem: Bundle.main.bundleIdentifier ?? "IOSDemo",
        category: "launch"
    )

    func measure<T>(_ name: StaticString, _ work: () throws -> T) rethrows -> T {
        let id = signposter.makeSignpostID()
        let state = signposter.beginInterval(name, id: id)
        defer { signposter.endInterval(name, state) }
        return try work()
    }
}

struct PerformanceDemoView: View {
    @State private var report = "点按钮模拟一次分阶段初始化"
    private let tracer = LaunchTracer()

    var body: some View {
        ScrollView {
            LazyVStack(alignment: .leading, spacing: AppTheme.spacingM, pinnedViews: []) {
                Group {
                    Text("OSSignposter 阶段标记").font(.headline)
                    Button("模拟启动分段") {
                        var lines: [String] = []
                        let config = tracer.measure("config") {
                            Thread.sleep(forTimeInterval: 0.02)
                            return "配置"
                        }
                        lines.append("\(config)：20 ms")
                        let cache = tracer.measure("cache") {
                            Thread.sleep(forTimeInterval: 0.05)
                            return "缓存预热"
                        }
                        lines.append("\(cache)：50 ms")
                        report = lines.joined(separator: " / ") + "\n用 Instruments 的 os_signposts 轨道可看到对应区间"
                    }
                    .buttonStyle(.borderedProminent)
                    Text(report)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }

                Divider()

                Group {
                    Text("LazyVStack 懒加载 500 行").font(.headline)
                    Text("只有进入可视区域的行才会创建视图")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                    ForEach(1...500, id: \.self) { i in
                        HStack {
                            Text("行 \(i)")
                            Spacer()
                            Image(systemName: "circle.fill")
                                .font(.caption)
                                .foregroundStyle(.blue.opacity(0.4))
                        }
                        .padding(.vertical, 6)
                    }
                }
            }
            .padding()
        }
        .navigationTitle("性能与流畅度")
    }
}
