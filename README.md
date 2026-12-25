# IOSDemo

《iOS 入门到进阶》系列文章的配套可运行示例工程，用 SwiftUI 为主、UIKit 补位，覆盖从基础语法到工程实践的 30 多个可交互演示页。

## 环境要求

- Xcode 15 及以上（本机验证使用新版 Xcode，编译 0 error / 0 warning）
- iOS 16.0 及以上（SwiftData 相关页面用 `#if canImport(SwiftData)` 隔离，需 iOS 17+ 才显示）
- 无第三方依赖，纯 SwiftUI + 系统框架

## 运行

1. 用 Xcode 打开 `IOSDemo.xcodeproj`
2. 顶部 scheme 选 `IOSDemo`，设备选任意 iPhone 模拟器
3. `Cmd + R` 运行；`Cmd + U` 跑单元测试

命令行构建 / 测试：

```bash
xcodebuild -project IOSDemo.xcodeproj -scheme IOSDemo \
  -destination 'platform=iOS Simulator,name=iPhone 16 Pro' build

xcodebuild -project IOSDemo.xcodeproj -scheme IOSDemo \
  -destination 'platform=iOS Simulator,name=iPhone 16 Pro' test
```

## 目录结构

```
IOSDemo/
├── IOSDemoApp.swift        # 入口：装配 EnvironmentObject、NavigationStack
├── ContentView.swift       # 首页目录：List + Section + NavigationLink(value:)
├── Core/                   # 基础设施：路由、Store、网络、存储、Keychain、主题等
├── Features/               # 每个演示页对应一个 *DemoView.swift
├── Assets.xcassets/        # 图标与强调色
└── Info.plist              # 权限描述、后台任务标识等配置
IOSDemoTests/
└── IOSDemoTests.swift      # 单元测试：网络打桩、错误分类、文件读写、引用循环对照等
generate_project.py         # 脚本化生成 .xcodeproj（新增源码文件后可重跑）
```

## 文章对照

每篇文章对应 Demo 的哪个页面、哪个源码文件、读完怎么动手改，见 [PRACTICE.md](PRACTICE.md)。

## 演示模块

| 分组 | 模块 |
| --- | --- |
| 基础篇 | 布局与 Modifier、状态与绑定、列表与导航、表单与输入 |
| 工程篇 | 生命周期与后台、构建与依赖配置 |
| 进阶篇 | 网络层、本地存储、SwiftData（iOS 17+）、并发与异步序列、Combine 防抖、UIKit 互操作、手势与动画 |
| 高级篇 | 自定义绘制、架构与依赖注入、导航架构、设计系统、性能与流畅度、内存管理、崩溃与监控 |
| 专家与生态篇 | 音视频播放、相机与图像处理、通知与后台、安全与隐私、实时通信、多平台与系统能力、上架与分发、完整项目实战 |

## 说明

- 部分能力依赖真机或特殊环境，例如相机、Face ID、Keychain 共享、推送、实时活动，在模拟器上会给出提示或直接跳过，这是预期行为。
- `generate_project.py` 用于把源码文件重新收集成 Xcode 工程，如果目标 `.xcodeproj` 已存在需要先删除再运行。
- 本仓库只包含示例代码，对应文章中的 API 均按苹果官方文档核实；如遇 SDK 版本差异，以本机 Xcode 报错为准调整。
