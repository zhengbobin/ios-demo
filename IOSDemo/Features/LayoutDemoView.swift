//
//  LayoutDemoView.swift
//  对应第 4 篇：Modifier 顺序、Stack、LazyVGrid、GeometryReader
//

import SwiftUI

struct LayoutDemoView: View {
    @State private var columns = 2

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                // 1. Modifier 顺序：写在越靠后的越外层
                // Group 用来把一组视图合并为一个，避免单个 ViewBuilder 超过 10 个子视图
                Group {
                    Text("顺序决定外观").font(.headline)
                    HStack(spacing: 16) {
                        Text("A")
                            .padding()
                            .background(.yellow)
                        Text("B")
                            .background(.yellow)
                            .padding()
                    }
                    Text("A：背景只包文字；B：背景包住文字和内边距")
                        .font(.caption).foregroundStyle(.secondary)
                }

                Divider()

                // 2. HStack + Spacer：把内容推向两端
                Text("HStack 与 Spacer").font(.headline)
                HStack {
                    Image(systemName: "star.fill").foregroundStyle(.orange)
                    Spacer()
                    Text("4.9 分")
                }
                .padding()
                .background(.quaternary, in: RoundedRectangle(cornerRadius: 10))

                // 3. LazyVGrid：按列数自适应网格
                Text("LazyVGrid 网格（当前 \(columns) 列）").font(.headline)
                Button("切换列数") { columns = columns == 2 ? 3 : 2 }
                    .buttonStyle(.bordered)

                LazyVGrid(columns: grid, spacing: 10) {
                    ForEach(items, id: \.self) { i in
                        Text("卡片 \(i)")
                            .frame(maxWidth: .infinity, minHeight: 50)
                            .background(.blue.opacity(0.12), in: RoundedRectangle(cornerRadius: 8))
                    }
                }

                // 4. GeometryReader 读出父容器宽度，按需决定自身宽度
                Text("GeometryReader 按容器宽度排版").font(.headline)
                GeometryReader { geo in
                    Text("容器宽度：\(Int(geo.size.width)) pt")
                        .font(.caption)
                        .frame(width: geo.size.width * 0.6)
                }
                .frame(height: 30)
            }
            .padding()
        }
        .navigationTitle("布局与 Modifier")
    }

    /// 网格数据和列定义放到计算属性里，让 body 只描述界面结构
    private var items: [Int] { Array(1...9) }
    private var grid: [GridItem] {
        Array(repeating: GridItem(.flexible(), spacing: 10), count: columns)
    }
}
