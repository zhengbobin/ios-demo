//
//  IOSDemoApp.swift
//  《iOS 入门到进阶》配套示例
//
//  对应第 1、6、8 篇：App 入口、NavigationStack 路由、scenePhase 生命周期、
//  深链入口。部署目标 iOS 16，使用 Xcode 14 及以上均可编译。
//

import SwiftUI

@main
struct IOSDemoApp: App {
    // 读取当前场景状态（.active / .inactive / .background）
    @Environment(\.scenePhase) private var scenePhase

    // 谁创建这个对象，谁就用 @StateObject：SwiftUI 会替它保住生命周期
    @StateObject private var store = DemoStore()

    // 第 23 篇：导航栈集中到 AppRouter，子视图可通过环境压栈 / 回根
    @StateObject private var router = AppRouter()

    init() {
        // 注册 UserDefaults 默认值（第 13 篇）
        DemoSettings.registerDefaults()
    }

    var body: some Scene {
        WindowGroup {
            NavigationStack(path: $router.path) {
                ContentView()
                    // 把共享状态与路由器注入环境，深层子视图用 @EnvironmentObject 读取
                    .environmentObject(store)
                    .environmentObject(router)
                    // 统一注册路由表：AppRoute 枚举决定每个页面怎么构造
                    .navigationDestination(for: AppRoute.self) { route in
                        destination(for: route)
                    }
                    // 处理 myapp://demo/xxx 这类自定义深链
                    .onOpenURL { url in
                        if let route = AppRoute(url: url) {
                            router.push(route)
                        }
                    }
            }
        }
        // iOS 16 的 onChange 是单参数闭包（iOS 17 起才有 oldValue, newValue 两参数版）
        .onChange(of: scenePhase) { phase in
            store.handleScenePhase(phase)
        }
    }

    // @ViewBuilder 允许一个函数按条件返回不同的 View 组合
    @ViewBuilder
    private func destination(for route: AppRoute) -> some View {
        switch route {
        case .layout:   LayoutDemoView()
        case .state:    StateDemoView()
        case .list:     ListNavDemoView()
        case .form:     FormDemoView()
        case .lifecycle: LifecycleDemoView()
        case .config:   ConfigDemoView()
        case .network:     NetworkDemoView()
        case .storage:     StorageDemoView()
        case .swiftData:   swiftDataDestination()
        case .concurrency: ConcurrencyDemoView()
        case .combine:     CombineDemoView()
        case .uikit:       UIKitBridgeDemoView()
        case .animation:   AnimationDemoView()
        case .drawing:     CustomDrawingDemoView()
        case .architecture, .di: ArchitectureDemoView()
        case .navigation:  NavigationDemoView()
        case .designSystem: DesignSystemDemoView()
        case .performance: PerformanceDemoView()
        case .memory:      MemoryDemoView()
        case .monitoring:  MonitoringDemoView()
        case .media:         MediaDemoView()
        case .camera:        CameraFilterDemoView()
        case .notification:  NotificationDemoView()
        case .security:      SecurityDemoView()
        case .realtime:      RealtimeDemoView()
        case .systemEntry:   SystemEntryDemoView()
        case .releaseCheck:  ReleaseCheckDemoView()
        case .practice:      ProjectPracticeDemoView()
        }
    }

    /// SwiftData 依赖 iOS 17+ SDK；用 Xcode 15+ 打开且部署目标升到 17 时，
    /// 在 WindowGroup 上追加 .modelContainer(for: ReadingBook.self) 即可运行该页面
    @ViewBuilder
    private func swiftDataDestination() -> some View {
#if canImport(SwiftData)
        if #available(iOS 17.0, *) {
            SwiftDataDemoView()
        } else {
            Text("SwiftData 需要 iOS 17 及以上系统").foregroundStyle(.secondary)
        }
#else
        Text("请用 Xcode 15+（iOS 17 SDK）打开以查看 SwiftData 示例")
            .foregroundStyle(.secondary)
#endif
    }
}

struct IOSDemoApp_Previews: PreviewProvider {
    static var previews: some View {
        ContentView().environmentObject(DemoStore())
    }
}
