//
//  NavigationDemoView.swift
//  对应第 23 篇：NavigationPath、深链解析与 Codable 快照
//

import SwiftUI

struct NavigationDemoView: View {
    @EnvironmentObject private var router: AppRouter
    @State private var urlText = "myapp://demo/drawing"
    @State private var parseResult = "输入形如 myapp://demo/drawing 的地址"

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: AppTheme.spacingM) {
                Text("深链 → 路由").font(.headline)
                TextField("myapp://demo/...", text: $urlText)
                    .textFieldStyle(.roundedBorder)
                    .autocapitalization(.none)
                    .autocorrectionDisabled()

                HStack {
                    Button("解析并跳转") {
                        guard let url = URL(string: urlText),
                              let route = AppRoute(url: url) else {
                            parseResult = "无法识别该地址"
                            return
                        }
                        // 深链入栈前先回根，避免构造不存在的父级页面
                        router.popToRoot()
                        router.push(route)
                        parseResult = "已解析为 \(route) 并跳转"
                    }
                    .buttonStyle(.borderedProminent)

                    Button("回根") { router.popToRoot() }
                        .buttonStyle(.bordered)
                }
                Text(parseResult)
                    .font(.caption)
                    .foregroundStyle(.secondary)

                Divider()

                Group {
                    Text("NavigationPath 状态").font(.headline)
                    Text("当前栈深度：\(router.path.count)")
                    Text("Codable 快照：\(router.encodedSnapshot()?.count ?? 0) 字节")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                    Button("返回一层") { router.pop() }
                        .buttonStyle(.bordered)
                }
            }
            .padding()
        }
        .navigationTitle("导航架构")
    }
}
