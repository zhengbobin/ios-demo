//
//  SystemEntryDemoView.swift
//  对应第 34 篇：App Group 共享存储、App Intents（条件编译）、跨平台适配
//

import SwiftUI

#if canImport(AppIntents)
import AppIntents
#endif

/// 演示主 App 与 Widget / App Intents 共享数据的最小封装
/// 真实项目必须给主 App 与扩展都勾上同一个 App Group，并改用
/// FileManager.containerURL(forSecurityApplicationGroupIdentifier:)
struct SharedDefaults {
    static let suiteName = "group.com.internetdevstation.iosdemo"

    static var defaults: UserDefaults {
        UserDefaults(suiteName: suiteName) ?? .standard
    }

    static func append(_ text: String) {
        var list = defaults.stringArray(forKey: "sharedNotes") ?? []
        list.append(text)
        defaults.set(list, forKey: "sharedNotes")
    }

    static var notes: [String] {
        defaults.stringArray(forKey: "sharedNotes") ?? []
    }
}

#if canImport(AppIntents)
struct QuickNoteIntent: AppIntent {
    static var title: LocalizedStringResource = "快速记一条灵感"
    static var description = IntentDescription("不打开 App 也能往共享列表写一条灵感")

    @Parameter(title: "内容")
    var text: String

    func perform() async throws -> some IntentResult {
        SharedDefaults.append(text)
        return .result()
    }
}

struct DemoShortcuts: AppShortcutsProvider {
    static var appShortcuts: [AppShortcut] {
        AppShortcut(
            intent: QuickNoteIntent(),
            phrases: ["用 \(.applicationName) 记灵感"],
            shortTitle: "快速记灵感",
            systemImageName: "square.and.pencil"
        )
    }
}
#endif

struct SystemEntryDemoView: View {
    @State private var draft = "来自主 App 的灵感"
    @State private var notes: [String] = []
    @State private var message = "写入后会把数据落到共享容器（示例用 UserDefaults suite）"

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                Group {
                    Text("App Group 共享存储").font(.headline)
                    TextField("输入一条内容", text: $draft)
                        .textFieldStyle(.roundedBorder)
                    HStack {
                        Button("写入共享容器") {
                            SharedDefaults.append(draft)
                            notes = SharedDefaults.notes
                        }
                        Button("读取") { notes = SharedDefaults.notes }
                    }
                    .buttonStyle(.bordered)

                    Text(message).font(.caption).foregroundStyle(.secondary)
                    if !notes.isEmpty {
                        ForEach(notes, id: \.self) { note in
                            Text("- \(note)").font(.footnote)
                        }
                    }
                }

                Group {
                    Text("App Intents（iOS 16+）").font(.headline)
#if canImport(AppIntents)
                    Text("QuickNoteIntent / DemoShortcuts 已编译进本工程，可在「快捷指令」App 与 Siri 中使用")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
#else
                    Text("当前 SDK 不包含 AppIntents 框架")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
#endif
                    Text("意图运行在扩展进程，perform() 里只能访问共享容器或服务端")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }

                Group {
                    Text("跨平台适配").font(.headline)
                    platformBadge
                    Text("业务层做成共享 Swift Package，系统能力用 #if os / canImport 隔离")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            }
            .padding()
        }
        .navigationTitle("多平台与系统能力")
        .onAppear { notes = SharedDefaults.notes }
    }

    @ViewBuilder
    private var platformBadge: some View {
        #if os(iOS)
        Label("当前运行在 iOS / iPadOS", systemImage: "iphone")
            .foregroundStyle(.blue)
        #elseif os(macOS)
        Label("当前运行在 macOS", systemImage: "laptopcomputer")
            .foregroundStyle(.purple)
        #else
        Label("其他 Apple 平台", systemImage: "globe")
        #endif
    }
}
