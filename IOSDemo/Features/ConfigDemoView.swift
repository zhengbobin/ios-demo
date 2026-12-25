//
//  ConfigDemoView.swift
//  对应第 9、10 篇：Info.plist 配置读取、条件编译、依赖管理说明
//

import SwiftUI

struct ConfigDemoView: View {
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("运行环境配置").font(.headline)
            Text("APIBaseURL：\(AppConfig.apiBaseURL)")
                .font(.footnote.monospaced())
                .padding()
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(.quaternary, in: RoundedRectangle(cornerRadius: 10))

            Text("编译期开关").font(.headline)
            #if DEBUG
            Text("DEBUG：当前为调试构建，可输出详细日志")
                .foregroundStyle(.orange)
            #else
            Text("RELEASE：当前为发布构建，关闭调试日志")
                .foregroundStyle(.green)
            #endif

            Divider()

            Text("工程约定").font(.headline)
            VStack(alignment: .leading, spacing: 8) {
                Text("• 最低部署目标：iOS 16")
                Text("• 依赖管理：Swift Package Manager")
                Text("• 共享状态：ObservableObject + @StateObject")
                Text("• 环境切换：xcconfig + Info.plist + 多 Scheme")
            }
            .font(.footnote)
            .foregroundStyle(.secondary)

            Spacer()
        }
        .padding()
        .navigationTitle("构建与依赖配置")
    }
}

enum AppConfig {
    /// 从 Info.plist 读取 xcconfig 注入的 API 地址，避免硬编码在代码里
    static var apiBaseURL: String {
        Bundle.main.object(forInfoDictionaryKey: "APIBaseURL") as? String ?? "未配置"
    }
}
