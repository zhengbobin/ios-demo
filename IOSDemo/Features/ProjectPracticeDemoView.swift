//
//  ProjectPracticeDemoView.swift
//  对应第 36 篇：完整项目实战——「灵感收集」最小闭环
//
//  离线优先：先写本地文件并标记未同步，联网后的补传由同步服务负责。
//  界面只依赖 InspirationRepository 协议，替换实现即可切换存储方式。
//

import SwiftUI

struct ProjectPracticeDemoView: View {
    @StateObject private var viewModel = InspirationViewModel(repository: InspirationFileStore())
    @State private var draft = ""

    var body: some View {
        List {
            Section {
                HStack {
                    TextField("记一条灵感", text: $draft)
                        .textFieldStyle(.roundedBorder)
                    Button("保存") {
                        let text = draft
                        draft = ""
                        Task { await viewModel.add(text) }
                    }
                    .buttonStyle(.borderedProminent)
                    .disabled(draft.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                }
                TextField("搜索关键词", text: $viewModel.keyword)
                    .textFieldStyle(.roundedBorder)
                Text("共 \(viewModel.items.count) 条，待同步 \(viewModel.pendingCount) 条")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }

            Section("列表（按更新时间倒序）") {
                if viewModel.filteredItems.isEmpty {
                    Text("还没有灵感，先写一条吧")
                        .foregroundStyle(.secondary)
                } else {
                    ForEach(viewModel.filteredItems) { item in
                        row(for: item)
                    }
                }
            }

            if let error = viewModel.errorMessage {
                Section("错误") {
                    Text(error).foregroundStyle(.red).font(.footnote)
                }
            }
        }
        .navigationTitle("灵感收集（实战）")
        .task { await viewModel.load() }
    }

    private func row(for item: Inspiration) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(item.text)
            HStack(spacing: 8) {
                Text(item.updatedAt, style: .time)
                    .font(.caption)
                    .foregroundStyle(.secondary)
                Label(item.synced ? "已同步" : "待同步",
                      systemImage: item.synced ? "checkmark.icloud" : "icloud.and.arrow.up")
                    .font(.caption)
                    .foregroundStyle(item.synced ? .green : .orange)
                Spacer()
                if !item.synced {
                    Button("标记同步") {
                        Task { await viewModel.markSynced(item) }
                    }
                    .font(.caption)
                    .buttonStyle(.bordered)
                }
            }
        }
        .swipeActions(edge: .trailing) {
            Button(role: .destructive) {
                Task { await viewModel.delete(item) }
            } label: {
                Label("删除", systemImage: "trash")
            }
        }
    }
}
