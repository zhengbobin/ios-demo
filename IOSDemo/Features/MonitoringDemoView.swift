//
//  MonitoringDemoView.swift
//  对应第 27 篇：os.Logger 分级、隐私打码与线上监控说明
//

import SwiftUI
import os

private extension Logger {
    static let demo = Logger(subsystem: Bundle.main.bundleIdentifier ?? "IOSDemo", category: "monitoring")
}

struct MonitoringDemoView: View {
    @State private var logText = "点按钮写入一条分级日志（在 Console 中按 subsystem 过滤）"

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: AppTheme.spacingM) {
                Text("os.Logger 分级与隐私").font(.headline)
                HStack {
                    Button("info") {
                        Logger.demo.info("页面加载完成，耗时 \(12, privacy: .public) ms")
                        logText = "已写入 .info：耗时标记 .public，其他内容默认打码"
                    }
                    .buttonStyle(.bordered)

                    Button("error") {
                        Logger.demo.error("模拟请求失败：token=secret123（默认 .auto 会打码）")
                        logText = "已写入 .error：敏感字段默认显示为 <private>"
                    }
                    .buttonStyle(.bordered)
                }
                Text(logText)
                    .font(.caption)
                    .foregroundStyle(.secondary)

                Divider()

                Group {
                    Text("线上监控版本边界").font(.headline)
                    Text("""
                    · 崩溃符号化依赖 dSYM 与 UUID 匹配，务必归档保存 .xcarchive
                    · SIGKILL（Jetsam / 看门狗）App 内抓不到，需看系统侧报告
                    · iOS 27+ MetricKit：MetricManager 的 metricReports / diagnosticReports 异步序列
                    · iOS 13–26：MXMetricManager + MXMetricManagerSubscriber（iOS 27 起为 legacy）
                    · 指标报告最多每天一次，诊断报告在可用时立即到达
                    """)
                    .font(.caption)
                    .foregroundStyle(.secondary)
                }
            }
            .padding()
        }
        .navigationTitle("崩溃与监控")
    }
}
