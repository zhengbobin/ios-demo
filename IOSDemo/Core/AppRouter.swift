//
//  AppRouter.swift
//  对应第 23 篇：用 NavigationPath 集中管理导航栈
//

import SwiftUI

@MainActor
final class AppRouter: ObservableObject {
    @Published var path = NavigationPath()

    func push(_ route: AppRoute) { path.append(route) }

    func pop() {
        guard !path.isEmpty else { return }
        path.removeLast()
    }

    func popToRoot() { path = NavigationPath() }

    /// 需要跨进程恢复时，先取 path.codable（遵循 Codable），再编码保存
    func encodedSnapshot() -> Data? {
        guard let codable = path.codable else { return nil }
        return try? JSONEncoder().encode(codable)
    }
}
