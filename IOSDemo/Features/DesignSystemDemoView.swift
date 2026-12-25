//
//  DesignSystemDemoView.swift
//  对应第 24 篇：设计 Token、深色模式、动态字体与本地化文案
//

import SwiftUI

struct PrimaryButton: View {
    let title: LocalizedStringKey
    var isLoading = false
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack {
                if isLoading { ProgressView().tint(.white) }
                Text(title)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 12)
            .background(AppTheme.brand, in: RoundedRectangle(cornerRadius: AppTheme.radiusButton))
            .foregroundStyle(.white)
        }
        .disabled(isLoading)
    }
}

struct DesignSystemDemoView: View {
    // @ScaledMetric 随系统字号自动缩放，必须是视图实例属性
    @ScaledMetric(relativeTo: .body) private var avatarSize: CGFloat = 56
    @State private var forceDark = false
    @State private var largeText = false
    @State private var submitted = false

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: AppTheme.spacingM) {
                Group {
                    Text("语义 Token").font(.headline)
                    HStack(spacing: AppTheme.spacingM) {
                        Image(systemName: "person.circle.fill")
                            .resizable()
                            .frame(width: avatarSize, height: avatarSize)
                            .foregroundStyle(AppTheme.brand)
                        VStack(alignment: .leading) {
                            Text("用户名").font(.headline)
                            Text("副标题使用 secondary 语义色")
                                .font(.subheadline)
                                .foregroundStyle(AppTheme.textSecondary)
                        }
                    }
                    .padding(AppTheme.spacingM)
                    .background(AppTheme.surface, in: RoundedRectangle(cornerRadius: AppTheme.radiusCard))
                }

                Group {
                    Toggle("强制深色模式", isOn: $forceDark)
                    Toggle("放大动态字体", isOn: $largeText)
                    PrimaryButton(title: "提交示例") { submitted.toggle() }
                    if submitted {
                        Text("已提交（LocalizedStringKey 可本地化）")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                }
            }
            .padding()
        }
        .navigationTitle("设计系统")
        .preferredColorScheme(forceDark ? .dark : nil)
        .dynamicTypeSize(largeText ? .xxxLarge : .large)
    }
}
