//
//  ListNavDemoView.swift
//  对应第 6 篇：List、searchable、swipeActions、sheet、dismiss
//

import SwiftUI

struct ListNavDemoView: View {
    @State private var query = ""
    @State private var items = ["Swift 基础", "SwiftUI 布局", "状态管理", "网络请求", "后台任务"]
    // sheet(item:) 要求 item 遵循 Identifiable，String 不满足，故包一层模型
    private struct EditTarget: Identifiable {
        let id = UUID()
        let title: String
    }
    @State private var editingItem: EditTarget?
    @Environment(\.dismiss) private var dismiss

    private var filtered: [String] {
        query.isEmpty ? items : items.filter { $0.localizedCaseInsensitiveContains(query) }
    }

    var body: some View {
        List {
            ForEach(filtered, id: \.self) { item in
                HStack {
                    Text(item)
                    Spacer()
                    Button("编辑") { editingItem = EditTarget(title: item) }
                        .buttonStyle(.borderless)
                }
                .swipeActions(edge: .trailing, allowsFullSwipe: true) {
                    Button(role: .destructive) {
                        items.removeAll { $0 == item }
                    } label: {
                        Label("删除", systemImage: "trash")
                    }
                }
            }
        }
        .searchable(text: $query, prompt: "搜索主题")
        .navigationTitle("列表与导航")
        // sheet(item:) 传可选值：非 nil 时弹出并自动带上该值
        .sheet(item: $editingItem) { target in
            EditSheetView(item: target.title)
        }
        .toolbar {
            ToolbarItem(placement: .navigationBarTrailing) {
                Button("关闭") { dismiss() }
            }
        }
    }
}

private struct EditSheetView: View {
    let item: String
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            VStack(spacing: 16) {
                Text("正在编辑：\(item)")
                Button("完成") { dismiss() }
                    .buttonStyle(.borderedProminent)
            }
            .padding()
            .navigationTitle("编辑")
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("取消") { dismiss() }
                }
            }
        }
    }
}
