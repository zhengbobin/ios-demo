//
//  ContentView.swift
//  对应第 1、4、6 篇：首页目录用 List + Section + NavigationLink(value:)
//

import SwiftUI

struct ContentView: View {
    @EnvironmentObject var store: DemoStore

    var body: some View {
        List {
            Section("基础篇") {
                row("布局与 Modifier", subtitle: "Stack、顺序、网格、GeometryReader", route: .layout)
                row("状态与绑定", subtitle: "@State、@Binding、@StateObject", route: .state)
                row("列表与导航", subtitle: "List、路由、Sheet", route: .list)
                row("表单与输入", subtitle: "TextField、FocusState、校验", route: .form)
            }

            Section("工程篇") {
                row("生命周期与后台", subtitle: "scenePhase、后台任务、深链", route: .lifecycle)
                row("构建与依赖配置", subtitle: "Info.plist、条件编译、SPM", route: .config)
            }

            Section("进阶篇") {
                row("网络层", subtitle: "async/await、Codable、错误分类、Token 刷新", route: .network)
                row("本地存储", subtitle: "沙盒、UserDefaults、Codable 原子写", route: .storage)
                row("SwiftData（iOS 17+）", subtitle: "@Model、@Query、ModelContext", route: .swiftData)
                row("并发与异步序列", subtitle: "async let、actor、TaskGroup、AsyncStream", route: .concurrency)
                row("Combine 防抖", subtitle: "debounce + switchToLatest", route: .combine)
                row("UIKit 互操作", subtitle: "UIViewRepresentable + Coordinator", route: .uikit)
                row("手势与动画", subtitle: "DragGesture、matchedGeometryEffect", route: .animation)
            }

            Section("高级篇（工程实践）") {
                row("自定义绘制", subtitle: "Shape、Canvas、UIGraphicsImageRenderer", route: .drawing)
                row("架构与依赖注入", subtitle: "MVVM、协议抽象、EnvironmentKey", route: .architecture)
                row("导航架构", subtitle: "NavigationPath、深链、Codable 快照", route: .navigation)
                row("设计系统", subtitle: "Token、深色模式、动态字体、本地化", route: .designSystem)
                row("性能与流畅度", subtitle: "OSSignposter、LazyVStack", route: .performance)
                row("内存管理", subtitle: "strong / weak 引用循环对照", route: .memory)
                row("崩溃与监控", subtitle: "os.Logger、MetricKit 版本边界", route: .monitoring)
            }

            Section("专家与生态篇") {
                row("音视频播放", subtitle: "AVPlayer、字幕、后台播放", route: .media)
                row("相机与图像处理", subtitle: "PhotosPicker、Core Image、相机权限", route: .camera)
                row("通知与后台", subtitle: "本地通知、BGTaskScheduler、实时活动", route: .notification)
                row("安全与隐私", subtitle: "Keychain、Face ID、ATS、隐私清单", route: .security)
                row("实时通信", subtitle: "WebSocket、退避重连、MQTT 要点", route: .realtime)
                row("多平台与系统能力", subtitle: "App Group、App Intents、跨平台", route: .systemEntry)
                row("上架与分发", subtitle: "签名、TestFlight、审核自查", route: .releaseCheck)
                row("完整项目实战", subtitle: "灵感收集：离线优先、分层、测试", route: .practice)
            }

            Section {
                Text("已收藏示例：\(store.favoriteIDs.count) 项")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
        }
        .navigationTitle("iOS 入门到进阶")
        .toolbar {
            ToolbarItem(placement: .navigationBarTrailing) {
                EditButton()
            }
        }
    }

    /// 抽取公共行视图，避免重复代码
    private func row(_ title: String, subtitle: String, route: AppRoute) -> some View {
        NavigationLink(value: route) {
            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                Text(subtitle)
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            .padding(.vertical, 2)
        }
    }
}

struct ContentView_Previews: PreviewProvider {
    static var previews: some View {
        NavigationStack { ContentView() }
            .environmentObject(DemoStore())
            .environmentObject(AppRouter())
    }
}
