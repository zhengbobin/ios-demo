# 文章 × IOSDemo 对照实践指南

《iOS 入门到进阶》36 篇文章每一篇都能在 `IOSDemo` 里找到可以跑、可以改的落点。下面这份表就是「读到哪一篇、点开首页哪一行、改哪个文件」。

## 先跑起来

1. 用 Xcode 打开 `IOSDemo.xcodeproj`，scheme 选 `IOSDemo`，设备选任意 iPhone 模拟器，`Cmd + R`。
2. 首页是按分组排的目录（`ContentView.swift`），每一行就是下表中的「Demo 入口」。
3. 想看测试：`Cmd + U`，或

```bash
xcodebuild -project IOSDemo.xcodeproj -scheme IOSDemo \
  -destination 'platform=iOS Simulator,name=iPhone 16 Pro' test
```

## 每一篇都适用的三遍法

| 阶段 | 做什么 | 目的 |
| --- | --- | --- |
| 读前 | 先在首页点开对应页面玩一圈，不看代码 | 知道这一篇要解决什么问题 |
| 读中 | 对照文章里的代码片段，在 `IOSDemo` 里找到同名类型或方法 | 把概念钉到真实文件上 |
| 读后 | 按表格最后一列改一处，重新运行看变化 | 确认真的理解了，而不是看懂了 |

改完别忘了 `Cmd + Z` 或 `git checkout -- .` 还原，再进入下一篇。

## 对照表

### 基础篇（第 1-10 篇）

| 篇 | 文章主题 | Demo 入口（首页分组 → 行） | 源码位置 | 动手做一件事 |
| --- | --- | --- | --- | --- |
| 1 | Xcode 环境与第一个 SwiftUI 应用 | 启动即首页 | `IOSDemoApp.swift`、`ContentView.swift` | 改 `navigationTitle("iOS 入门到进阶")` 的文字，再在首页加一行自己的 `row(...)` |
| 2 | 值类型、可选值与协议 | 无独立页（看代码） | `Core/Router.swift`（`enum AppRoute: Hashable, Codable`）、`Core/LocalStore.swift`（`struct DemoNote` 与 `NoteStoring` 协议）、`Core/InspirationStore.swift`（`Inspiration` + `InspirationRepository`） | 给 `DemoNote` 加一个非可选字段 `var tag: String`，重启 App 看之前保存的笔记是否还能读出来 |
| 3 | 闭包、泛型与 Result Builder | 无独立页（看代码） | `Core/APIClient.swift` 的 `send<T: Decodable>`、`Core/BackoffCalculator.swift` 的 `map { ... }`、`IOSDemoApp.swift` 的 `@ViewBuilder func destination(for:)` | 把 `APIClient.send` 的返回类型改成一个新模型，体会泛型调用方不需要写强转 |
| 4 | SwiftUI 视图与布局 | 基础篇 → 布局与 Modifier | `Features/LayoutDemoView.swift` | 点「切换列数」；把 A/B 两个方块的 `.padding()` 与 `.background()` 调换顺序，看区别 |
| 5 | 状态与绑定 | 基础篇 → 状态与绑定 | `Features/StateDemoView.swift`、`Core/Store.swift` | 点「加一」，再点收藏按钮，回到首页看「已收藏示例」计数是否联动 |
| 6 | 列表与导航 | 基础篇 → 列表与导航 | `Features/ListNavDemoView.swift`、`Core/Router.swift`、`ContentView.swift` | 在 `ListNavDemoView` 里左滑删除一行、点「编辑」，再给 `searchable` 换个占位文案 |
| 7 | 表单与输入 | 基础篇 → 表单与输入 | `Features/FormDemoView.swift` | 故意输错手机号看校验，再点「完成」观察 `@FocusState` 的焦点跳转 |
| 8 | 应用生命周期与 Scene | 工程篇 → 生命周期与后台 | `Features/LifecycleDemoView.swift`、`IOSDemoApp.swift`（`scenePhase`、`onOpenURL`） | 切到后台再回来，看「当前场景状态」；在终端执行 `xcrun simctl openurl booted "myapp://demo/state"` 直接跳到状态页 |
| 9 | Swift Package Manager 与依赖管理 | 工程篇 → 构建与依赖配置（页面底部「工程约定」） | `ConfigDemoView.swift`、`generate_project.py` | 工程本身零第三方依赖，在 Xcode 的 Package Dependencies 里确认是空的；读一遍 `generate_project.py` 看 `.xcodeproj` 是怎么被收集出来的 |
| 10 | Build Settings、多环境与代码组织 | 工程篇 → 构建与依赖配置 | `Features/ConfigDemoView.swift`（`AppConfig` 读 Info.plist 的 `APIBaseURL`、`#if DEBUG`）、`IOSDemo/Info.plist` | 把 `Info.plist` 里的 `APIBaseURL` 改成别的地址重新运行，看页面上的值跟着变 |

### 进阶篇（第 11-20 篇）

| 篇 | 文章主题 | Demo 入口 | 源码位置 | 动手做一件事 |
| --- | --- | --- | --- | --- |
| 11 | 网络层基础、async/await 与 Codable | 进阶篇 → 网络层 | `Features/NetworkDemoView.swift`、`Core/APIClient.swift` | 点「发起请求」看正常/非法 JSON 两种结果，再在 `APIClient` 里加一个请求头字段 |
| 12 | 请求拦截、Token 刷新与 URLProtocol 打桩 | 进阶篇 → 网络层 | `Core/APIClient.swift`（`actor TokenRefresher`、`DemoMockProtocol`）、`NetworkDemoView.swift` | 点「演示并发 Token 刷新」，看多个请求只刷一次；点「取消当前任务」观察错误分支 |
| 13 | 沙盒目录、UserDefaults 与 Codable 持久化 | 进阶篇 → 本地存储 | `Features/StorageDemoView.swift`、`Core/LocalStore.swift`（`NoteFileStore` 原子写、`DemoSettings`） | 保存一条笔记后杀掉 App 重进，确认数据还在；再对照 `InMemoryNoteStore` 看协议抽象的意义 |
| 14 | SwiftData 与 Core Data 建模 | 进阶篇 → SwiftData（iOS 17+） | `Features/SwiftDataPreview.swift` | 本工程部署目标 iOS 16，`#if canImport(SwiftData)` 被隔离，页面上会显示提示；把部署目标临时改成 17 再看同一页 |
| 15 | Swift Concurrency、Actor 与 TaskGroup | 进阶篇 → 并发与异步序列 | `Features/ConcurrencyDemoView.swift`（`actor DemoCounter`、`async let`、限流 TaskGroup） | 点「actor 并发累加」看结果稳定；把 TaskGroup 并发上限从 3 改成 1，对比耗时 |
| 16 | AsyncSequence、AsyncStream 与 Combine 的取舍 | 进阶篇 → 并发与异步序列 | `Features/ConcurrencyDemoView.swift`（`AsyncStream`、`onTermination`） | 点「启动事件流」→「送入一个事件」→「结束并清理」，看缓冲策略只留最新一条的效果 |
| 17 | Combine 响应式、防抖与内存管理 | 进阶篇 → Combine 防抖 | `Features/CombineDemoView.swift`（`debounce` + `removeDuplicates` + `map` + `switchToLatest`） | 在搜索框快速输入一串词，看 `requestCount` 明显小于输入次数；把防抖时间从 300ms 改大再看 |
| 18 | SwiftUI 与 UIKit 双向互操作 | 进阶篇 → UIKit 互操作 | `Features/UIKitBridgeDemoView.swift`（`UIViewRepresentable` + `Coordinator` + `UIPageControl`） | 点「上一页/下一页」，看 `UIPageControl` 圆点与 SwiftUI 的「当前页」文字双向同步 |
| 19 | 手势、隐式动画与共享元素转场 | 进阶篇 → 手势与动画 | `Features/AnimationDemoView.swift` | 拖动卡片后点「重置位置」；点「展开」看 `matchedGeometryEffect` 的共享元素转场 |
| 20 | 自定义绘制、Canvas 与 Core Graphics | 进阶篇 → 自定义绘制 | `Features/CustomDrawingDemoView.swift`（`WaveShape`、`LineChart`、`UIGraphicsImageRenderer`） | 改 `WaveShape` 的相位参数看波形变化；点「生成徽章」导出图片 |

### 高级篇（第 21-28 篇）

| 篇 | 文章主题 | Demo 入口 | 源码位置 | 动手做一件事 |
| --- | --- | --- | --- | --- |
| 21 | MVVM、VIPER、TCA 对比与架构选型 | 高级篇 → 架构与依赖注入 | `Features/ArchitectureDemoView.swift`、`Core/DependencyContainer.swift`（`CounterRepository`、`CounterViewModel`） | 点「+1 并保存」「重新读取」；把注入的 `UserDefaultsCounterRepository` 换成 `StubCounterRepository` 感受可替换性 |
| 22 | 依赖注入、协议解耦与 Swift 宏 | 高级篇 → 架构与依赖注入 | `Core/DependencyContainer.swift`（`AppContainer`、`PriceCalculator`）、`Features/ArchitectureDemoView.swift`（`EnvironmentKey` 注入） | 点「计算」看 `PriceCalculator` 结果；改 `EnvironmentKey` 的默认值，看页面读到的服务是否变化 |
| 23 | NavigationStack 路由、Coordinator 与 Deep Link | 高级篇 → 导航架构 | `Features/NavigationDemoView.swift`、`Core/AppRouter.swift` | 点「解析并跳转」，再点「返回一层」「回根」，看「当前栈深度」；然后把路由快照 `Codable` 后打印出来 |
| 24 | 设计系统、深色模式、动态字体与本地化 | 高级篇 → 设计系统 | `Features/DesignSystemDemoView.swift`、`Core/AppTheme.swift` | 切系统深色模式看语义色是否自动适配；把 `AppTheme.spacingM` 改大，观察所有引用处一起变 |
| 25 | 性能分析、启动优化与流畅度 | 高级篇 → 性能与流畅度 | `Features/PerformanceDemoView.swift`（`OSSignposter`、`LazyVStack`） | 点「模拟启动分段」后到 Instruments 的 os_signpost 轨道里找这些区间；滚动 500 行的懒加载列表 |
| 26 | ARC、引用循环、闭包捕获与泄漏排查 | 高级篇 → 内存管理 | `Features/MemoryDemoView.swift`（`strong` / `weak` 对照） | 先点「strong 版本」看页面上的父对象释放计数与控制台有没有 `deinit` 打印，再点「weak 版本」对比；对应测试 `testWeakDelegateDoesNotRetainParent` |
| 27 | 崩溃符号化、MetricKit 与线上监控 | 高级篇 → 崩溃与监控 | `Features/MonitoringDemoView.swift`（`os.Logger` 分级、隐私打码） | 点「info」「error」两个按钮，在 Xcode 控制台看不同级别与打码后的输出 |
| 28 | Swift Testing、XCTest、UI 测试与快照测试 | 测试 target（`Cmd + U`） | `IOSDemoTests/IOSDemoTests.swift` 的 17 个用例 | 挑一个用例（如 `testAPIClientClassifiesHTTPError`）把断言改错，看失败信息长什么样再改回来 |

### 专家与生态篇（第 29-36 篇）

| 篇 | 文章主题 | Demo 入口 | 源码位置 | 动手做一件事 |
| --- | --- | --- | --- | --- |
| 29 | AVFoundation、AVPlayer、字幕与后台播放 | 专家与生态篇 → 音视频播放 | `Features/MediaDemoView.swift` | 点「加载示例 HLS 流并观察状态」看 KVO 状态流转，再点「打开 AVKit 系统播放器」实际播一段 |
| 30 | 相机采集、权限处理与 Core Image 滤镜 | 专家与生态篇 → 相机与图像处理 | `Features/CameraFilterDemoView.swift`（`PhotosPicker`、`CIFilter.sepiaTone` / `vignette`） | 点「检查相机授权」看权限状态；从相册选图后拖「滤镜强度」滑块 |
| 31 | 本地通知、APNs、后台任务与实时活动 | 专家与生态篇 → 通知与后台 | `Features/NotificationDemoView.swift` | 点「请求通知权限」，再点「10 秒后提醒」等通知弹出；点「提交一次后台刷新任务」看页面上返回的调度结果 |
| 32 | Keychain、Face ID、ATS 与隐私清单 | 专家与生态篇 → 安全与隐私 | `Features/SecurityDemoView.swift`、`Core/KeychainStore.swift` | 点「保存/读取/删除」走一遍 Keychain；点「检查可用性并验证」看模拟器上生物识别走到哪个分支 |
| 33 | WebSocket、MQTT、弱网与重连策略 | 专家与生态篇 → 实时通信 | `Features/RealtimeDemoView.swift`、`Core/BackoffCalculator.swift` | 连上默认的 `wss://echo.websocket.events` 发几条消息，看日志里的心跳与重连；页面下方有前 6 次退避区间 |
| 34 | WidgetKit、App Intents 与跨 Apple 平台 | 专家与生态篇 → 多平台与系统能力 | `Features/SystemEntryDemoView.swift`（`SharedDefaults`、`AppIntents`、`#if os`） | 点「写入共享容器」再点「读取」；本工程没有 Widget extension target，WidgetKit 部分按文章自己新建 target 练 |
| 35 | 签名机制、TestFlight、隐私清单与审核要点 | 专家与生态篇 → 上架与分发 | `Features/ReleaseCheckDemoView.swift`、`IOSDemo/Info.plist` | 点一遍发布自查清单；对照 `Info.plist` 里的权限描述，确认应用了哪一项。工程未内置 `PrivacyInfo.xcprivacy`，按文章自己补一份 |
| 36 | 从零搭一个完整 App | 专家与生态篇 → 完整项目实战 | `Features/ProjectPracticeDemoView.swift`、`Core/InspirationStore.swift`（`Inspiration`、`InspirationRepository`、`InspirationFileStore`、`InspirationViewModel`） | 点「保存」加几条灵感，重启 App 确认数据在；点「标记同步」把待同步数清零。对应测试 `testInspirationOfflineFirstFlow` |

## 几类特殊情况的处理

- **没有独立页面的篇目（2、3、9）**：这三篇讲语言与工程机制，对应代码散在 `Core/` 与 `IOSDemoApp.swift`，按表中「源码位置」对照读，再用最后一列的改法验证。
- **需要更高系统版本（14）**：SwiftData 需要 iOS 17+，本工程部署目标是 iOS 16，所以用 `#if canImport(SwiftData)` 隔离，在 iOS 16 模拟器上点进去只会看到提示。想跑起来，把 target 的 Deployment Target 改成 17 即可。
- **没有独立 target 的（34 的 WidgetKit、35 的隐私清单）**：工程只包含主 App 与测试 target，Widget extension 与 `PrivacyInfo.xcprivacy` 需要按文章自己新建。
- **模拟器跑不全的（30 的相机采集、32 的 Face ID、31 的 APNs、实时活动）**：这些页面在模拟器上会走到「不可用 / 不支持」的分支，代码里已写明真机要接的东西，换真机再跑一次体验完整链路。
- **测试就是第 28 篇的实践**：17 个用例覆盖了路由解析、Store 收藏、APIClient 打桩解码与错误分类、文件读写、Stub 注入、路由快照、弱引用、退避计算、Keychain、离线优先流程，读一遍 `IOSDemoTests/IOSDemoTests.swift` 等于把前面各篇的断言再走一遍。
