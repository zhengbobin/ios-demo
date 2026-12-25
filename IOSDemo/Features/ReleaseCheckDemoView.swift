//
//  ReleaseCheckDemoView.swift
//  对应第 35 篇：上架前的签名、隐私清单与审核自查表
//

import SwiftUI

struct ReleaseCheckDemoView: View {
    struct CheckItem: Identifiable {
        let id: String
        let title: String
        let detail: String
    }

    let items: [CheckItem] = [
        .init(id: "version", title: "版本号已递增", detail: "CFBundleShortVersionString 与 CFBundleVersion 都已更新"),
        .init(id: "config", title: "Release 配置已核对", detail: "无调试日志，API 地址切到生产环境"),
        .init(id: "usage", title: "权限用途文案齐全", detail: "相机、通知、Face ID 等 UsageDescription 已写清用途"),
        .init(id: "privacy", title: "隐私清单有效", detail: "PrivacyInfo.xcprivacy 与隐私标签、实际行为一致"),
        .init(id: "account", title: "账号删除入口", detail: "支持注册的 App 已提供服务端账号与数据删除"),
        .init(id: "pay", title: "支付合规", detail: "数字内容走 In-App Purchase，没有第三方支付绕行"),
        .init(id: "testflight", title: "TestFlight 已验证", detail: "覆盖大/小屏与断网场景，无崩溃和占位内容"),
        .init(id: "signing", title: "签名与归档正常", detail: "Any iOS Device 归档成功，Validate App 通过"),
    ]

    @State private var checked: Set<String> = []

    var completedCount: Int { checked.count }

    var body: some View {
        List {
            Section {
                VStack(alignment: .leading, spacing: 6) {
                    Text("发布前自查").font(.headline)
                    ProgressView(value: Double(completedCount), total: Double(items.count))
                    Text("已完成 \(completedCount) / \(items.count)")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
                .padding(.vertical, 4)
            }

            Section("检查项") {
                ForEach(items) { item in
                    Button {
                        toggle(item.id)
                    } label: {
                        HStack(alignment: .top, spacing: 12) {
                            Image(systemName: checked.contains(item.id) ? "checkmark.circle.fill" : "circle")
                                .foregroundStyle(checked.contains(item.id) ? .green : .secondary)
                            VStack(alignment: .leading, spacing: 2) {
                                Text(item.title)
                                    .font(.body)
                                    .foregroundStyle(.primary)
                                Text(item.detail)
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                            }
                        }
                    }
                    .buttonStyle(.plain)
                }
            }

            Section("隐私清单要点") {
                Text("NSPrivacyTracking / NSPrivacyTrackingDomains 声明是否用于追踪")
                Text("NSPrivacyCollectedDataTypes 声明收集的数据类型与用途")
                Text("NSPrivacyAccessedAPITypes 声明 UserDefaults 等 Required Reason API")
            }
            .font(.footnote)
            .foregroundStyle(.secondary)
        }
        .navigationTitle("上架与分发")
        .toolbar {
            Button("重置") { checked.removeAll() }
        }
    }

    private func toggle(_ id: String) {
        if checked.contains(id) { checked.remove(id) } else { checked.insert(id) }
    }
}
