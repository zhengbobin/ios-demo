//
//  StateDemoView.swift
//  对应第 5 篇：@State、@Binding、@EnvironmentObject、@ObservedObject
//

import SwiftUI

struct StateDemoView: View {
    // @State：视图私有状态，SwiftUI 在视图外托管它的存储
    @State private var count = 0
    @State private var notify = true

    // @EnvironmentObject：从 App 入口注入的共享对象，不要在这里创建
    @EnvironmentObject var store: DemoStore

    var body: some View {
        VStack(spacing: 20) {
            Text("当前计数：\(count)").font(.title2)

            // 把读写权交给子视图，使用 $count 生成 Binding<Int>
            StepperRow(count: $count)

            // 子视图通过 @EnvironmentObject 读取同一个 store
            FavoriteButton(id: 1, title: "收藏这个示例")

            Toggle("开启通知（@Binding 子视图）", isOn: $notify)
                .padding()
                .background(.quaternary, in: RoundedRectangle(cornerRadius: 10))

            Text("收藏总数：\(store.favoriteIDs.count)")
                .font(.caption).foregroundStyle(.secondary)

            Spacer()
        }
        .padding()
        .navigationTitle("状态与绑定")
    }
}

/// 子视图不拥有 count，只通过 @Binding 读写父视图的值
private struct StepperRow: View {
    @Binding var count: Int

    var body: some View {
        HStack {
            Button("减一") { count -= 1 }
                .buttonStyle(.bordered)
            Button("加一") { count += 1 }
                .buttonStyle(.borderedProminent)
        }
    }
}

/// 通过 @EnvironmentObject 读共享 Store：它是外部注入的，不是本视图创建的
private struct FavoriteButton: View {
    let id: Int
    let title: String
    @EnvironmentObject var store: DemoStore

    var body: some View {
        Button(store.favoriteIDs.contains(id) ? "已收藏" : title) {
            store.toggleFavorite(id)
        }
        .buttonStyle(.bordered)
    }
}
