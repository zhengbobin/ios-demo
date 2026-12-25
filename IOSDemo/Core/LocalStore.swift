//
//  LocalStore.swift
//  对应第 13 篇：沙盒目录、UserDefaults、Codable 文件持久化与协议抽象
//

import Foundation

struct DemoNote: Codable, Identifiable, Equatable {
    let id: UUID
    var text: String
    var createdAt: Date

    init(text: String, createdAt: Date = Date()) {
        self.id = UUID()
        self.text = text
        self.createdAt = createdAt
    }
}

/// 抽出协议后，视图模型可以注入内存实现来单测，不必污染真实沙盒
protocol NoteStoring {
    func loadNotes() throws -> [DemoNote]
    func saveNotes(_ notes: [DemoNote]) throws
}

final class InMemoryNoteStore: NoteStoring {
    private var notes: [DemoNote] = []
    func loadNotes() throws -> [DemoNote] { notes }
    func saveNotes(_ newNotes: [DemoNote]) throws { notes = newNotes }
}

/// 用 Codable + JSON 文件保存，写入走临时文件再原子替换
final class NoteFileStore: NoteStoring {
    private let fileURL: URL
    private let encoder = JSONEncoder()
    private let decoder = JSONDecoder()

    init(fileURL: URL) {
        self.fileURL = fileURL
        encoder.dateEncodingStrategy = .iso8601
        decoder.dateDecodingStrategy = .iso8601
    }

    /// 按第 13 篇的约定，业务数据放 Application Support 而不是 Caches
    static func defaultStore() throws -> NoteFileStore {
        let fm = FileManager.default
        let dir = try fm.url(for: .applicationSupportDirectory,
                             in: .userDomainMask, appropriateFor: nil, create: true)
        let appDir = dir.appendingPathComponent("IOSDemo", isDirectory: true)
        if !fm.fileExists(atPath: appDir.path) {
            try fm.createDirectory(at: appDir, withIntermediateDirectories: true)
        }
        return NoteFileStore(fileURL: appDir.appendingPathComponent("notes.json"))
    }

    func loadNotes() throws -> [DemoNote] {
        guard FileManager.default.fileExists(atPath: fileURL.path) else { return [] }
        let data = try Data(contentsOf: fileURL)
        return try decoder.decode([DemoNote].self, from: data)
    }

    func saveNotes(_ notes: [DemoNote]) throws {
        let data = try encoder.encode(notes)
        let tmp = fileURL.deletingLastPathComponent()
            .appendingPathComponent(fileURL.lastPathComponent + ".tmp")
        try data.write(to: tmp, options: .atomic)
        do {
            _ = try FileManager.default.replaceItemAt(fileURL, withItemAt: tmp)
        } catch {
            try? FileManager.default.removeItem(at: tmp)
            throw error
        }
    }
}

/// UserDefaults 只放轻量配置；register(defaults:) 统一提供默认值
enum DemoSettings {
    private enum Key {
        static let showCompleted = "demo.showCompleted"
        static let launchCount = "demo.launchCount"
    }

    static func registerDefaults() {
        UserDefaults.standard.register(defaults: [
            Key.showCompleted: true,
            Key.launchCount: 0,
        ])
    }

    static var showCompleted: Bool {
        get { UserDefaults.standard.bool(forKey: Key.showCompleted) }
        set { UserDefaults.standard.set(newValue, forKey: Key.showCompleted) }
    }

    static var launchCount: Int {
        get { UserDefaults.standard.integer(forKey: Key.launchCount) }
        set { UserDefaults.standard.set(newValue, forKey: Key.launchCount) }
    }
}
