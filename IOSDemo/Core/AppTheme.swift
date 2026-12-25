//
//  AppTheme.swift
//  对应第 24 篇：设计系统的语义化 Token
//
//  颜色、间距、圆角集中在这里管理，View 里不写裸色值和魔法数字。
//  真正的 Color Set 应放在 Assets.xcassets 并配置 Any / Dark 两档；
//  这里用系统语义色演示同样的思路。
//

import SwiftUI

enum AppTheme {
    static let brand = Color.blue
    static let surface = Color(.secondarySystemBackground)
    static let textPrimary = Color.primary
    static let textSecondary = Color.secondary

    static let spacingXS: CGFloat = 4
    static let spacingS: CGFloat = 8
    static let spacingM: CGFloat = 16
    static let spacingL: CGFloat = 24

    static let radiusCard: CGFloat = 12
    static let radiusButton: CGFloat = 10
}
