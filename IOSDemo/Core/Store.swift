//
//  Store.swift
//  对应第 5、8 篇：ObservableObject + @Published 共享状态，以及 scenePhase 处理
//

import SwiftUI

/// 引用类型才会被多个视图共享；@Published 属性变化时通知所有订阅视图刷新
final class DemoStore: ObservableObject {
    @Published var favoriteIDs: Set<Int> = []
    @Published var lastScenePhaseDescription = "active"

    func toggleFavorite(_ id: Int) {
        if favoriteIDs.contains(id) {
            favoriteIDs.remove(id)
        } else {
            favoriteIDs.insert(id)
        }
    }

    /// 进入后台时只做轻量收尾，不发起新网络请求
    func handleScenePhase(_ phase: ScenePhase) {
        switch phase {
        case .active:
            lastScenePhaseDescription = "active（前台活跃）"
        case .inactive:
            lastScenePhaseDescription = "inactive（短暂失活）"
        case .background:
            lastScenePhaseDescription = "background（已进后台）"
        @unknown default:
            lastScenePhaseDescription = "未知状态"
        }
    }
}
