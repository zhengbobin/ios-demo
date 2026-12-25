//
//  Router.swift
//  对应第 6 篇：用 Hashable 枚举集中管理导航路由
//

import SwiftUI

/// 所有可跳转的示例页面都列在这里，避免把目标视图散落在各个 NavigationLink 里
enum AppRoute: Hashable, Codable {
    case layout
    case state
    case list
    case form
    case lifecycle
    case config
    case network
    case storage
    case swiftData
    case concurrency
    case combine
    case uikit
    case animation
    case drawing
    case architecture
    case di
    case navigation
    case designSystem
    case performance
    case memory
    case monitoring
    case media
    case camera
    case notification
    case security
    case realtime
    case systemEntry
    case releaseCheck
    case practice

    /// 解析形如 myapp://demo/layout 的自定义 URL Scheme
    init?(url: URL) {
        guard let components = URLComponents(url: url, resolvingAgainstBaseURL: false),
              components.scheme == "myapp",
              components.host == "demo" else {
            return nil
        }
        // URLComponents 没有 pathComponents，用 path 按 "/" 拆分
        switch components.path.split(separator: "/").first {
        case "layout":    self = .layout
        case "state":     self = .state
        case "list":      self = .list
        case "form":      self = .form
        case "lifecycle":   self = .lifecycle
        case "config":      self = .config
        case "network":     self = .network
        case "storage":     self = .storage
        case "swiftdata":   self = .swiftData
        case "concurrency": self = .concurrency
        case "combine":     self = .combine
        case "uikit":       self = .uikit
        case "animation":   self = .animation
        case "drawing":     self = .drawing
        case "architecture": self = .architecture
        case "di":          self = .di
        case "navigation":  self = .navigation
        case "design":      self = .designSystem
        case "performance": self = .performance
        case "memory":      self = .memory
        case "monitoring":  self = .monitoring
        case "media":         self = .media
        case "camera":        self = .camera
        case "notification":  self = .notification
        case "security":      self = .security
        case "realtime":      self = .realtime
        case "systementry":   self = .systemEntry
        case "releasecheck":  self = .releaseCheck
        case "practice":      self = .practice
        default:            return nil
        }
    }
}
