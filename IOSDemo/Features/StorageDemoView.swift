//
//  StorageDemoView.swift
//  对应第 13 篇：Codable 文件原子写入、UserDefaults 配置、协议抽象
//

import SwiftUI

@MainActor
final class StorageDemoViewModel: ObservableObject {
    @Published private(set) var notes: [DemoNote] = []
    @Published var draft = ""
    @Published var status = "数据保存在 Application Support/notes.json"

    private let store: NoteStoring

    init(store: NoteStoring? = nil) {
        if let store {
            self.store = store
        } else if let fileStore = try? NoteFileStore.defaultStore() {
            self.store = fileStore
        } else {
            self.store = InMemoryNoteStore()
        }
        load()
    }

    func load() {
        do {
            notes = try store.loadNotes()
        } catch {
            status = "读取失败：\(error.localizedDescription)"
        }
    }

    func addNote() {
        let text = draft.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !text.isEmpty else { return }
        var next = notes
        next.insert(DemoNote(text: text), at: 0)
        persist(next)
        draft = ""
    }

    func deleteNote(_ note: DemoNote) {
        persist(notes.filter { $0.id != note.id })
    }

    private func persist(_ newNotes: [DemoNote]) {
        do {
            try store.saveNotes(newNotes)
            notes = newNotes
            status = "已保存 \(notes.count) 条笔记"
        } catch {
            status = "保存失败：\(error.localizedDescription)"
        }
    }
}

struct StorageDemoView: View {
    @StateObject private var vm = StorageDemoViewModel()
    @AppStorage("demo.showCompleted") private var showHint = true

    var body: some View {
        List {
            Section {
                TextField("输入一条笔记", text: $vm.draft)
                Button("保存笔记") { vm.addNote() }
                    .disabled(vm.draft.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                Toggle("显示说明", isOn: $showHint)
                if showHint {
                    Text(vm.status)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            }

            Section("已持久化内容") {
                if vm.notes.isEmpty {
                    Text("还没有笔记，添加一条后重启 App 试试")
                        .foregroundStyle(.secondary)
                } else {
                    ForEach(vm.notes) { note in
                        HStack {
                            VStack(alignment: .leading, spacing: 2) {
                                Text(note.text)
                                Text(note.createdAt, style: .date)
                                    .font(.caption2)
                                    .foregroundStyle(.secondary)
                            }
                            Spacer()
                            Button("删除", role: .destructive) { vm.deleteNote(note) }
                                .buttonStyle(.borderless)
                        }
                    }
                }
            }
        }
        .navigationTitle("本地存储")
    }
}
