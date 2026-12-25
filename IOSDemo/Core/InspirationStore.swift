//
//  InspirationStore.swift
//  对应第 36 篇：完整项目实战的「离线优先 + 分层架构」最小闭环
//
//  Domain（模型与协议）与 Data（文件实现）分离，界面只依赖协议，
//  测试时可以把仓库换成内存实现，无需启动 App。
//

import Foundation

// MARK: - Domain 层

struct Inspiration: Identifiable, Codable, Equatable {
    var id: UUID
    var text: String
    var updatedAt: Date
    var synced: Bool
}

protocol InspirationRepository {
    func all() async throws -> [Inspiration]
    func save(_ item: Inspiration) async throws
    func delete(id: UUID) async throws
}

// MARK: - Data 层：本地文件仓库

final class InspirationFileStore: InspirationRepository {
    private let fileURL: URL
    private let queue = DispatchQueue(label: "com.demo.inspiration.file")

    init(fileURL: URL) {
        self.fileURL = fileURL
    }

    ///  Convenience：默认放在文档目录（真实 App 如需 Widget 共享，应改为 App Group 容器）
    convenience init() {
        let docs = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
        self.init(fileURL: docs.appendingPathComponent("inspirations.json"))
    }

    func all() async throws -> [Inspiration] {
        try await withCheckedThrowingContinuation { cont in
            queue.async {
                do { cont.resume(returning: try self.readLocked()) }
                catch { cont.resume(throwing: error) }
            }
        }
    }

    func save(_ item: Inspiration) async throws {
        try await mutate { items in
            if let idx = items.firstIndex(where: { $0.id == item.id }) {
                items[idx] = item
            } else {
                items.append(item)
            }
        }
    }

    func delete(id: UUID) async throws {
        try await mutate { items in items.removeAll { $0.id == id } }
    }

    private func readLocked() throws -> [Inspiration] {
        guard FileManager.default.fileExists(atPath: fileURL.path) else { return [] }
        let data = try Data(contentsOf: fileURL)
        return try JSONDecoder().decode([Inspiration].self, from: data)
    }

    /// 写临时文件再原子替换，避免中途崩溃留下半截 JSON
    private func writeLocked(_ items: [Inspiration]) throws {
        let data = try JSONEncoder().encode(items)
        let tmp = fileURL.deletingLastPathComponent()
            .appendingPathComponent("\(UUID().uuidString).tmp")
        try data.write(to: tmp, options: .atomic)
        if FileManager.default.fileExists(atPath: fileURL.path) {
            _ = try FileManager.default.replaceItemAt(fileURL, withItemAt: tmp)
        } else {
            try FileManager.default.moveItem(at: tmp, to: fileURL)
        }
    }

    private func mutate(_ body: @escaping (inout [Inspiration]) throws -> Void) async throws {
        try await withCheckedThrowingContinuation { cont in
            queue.async {
                do {
                    var items = try self.readLocked()
                    try body(&items)
                    try self.writeLocked(items)
                    cont.resume()
                } catch {
                    cont.resume(throwing: error)
                }
            }
        }
    }
}

// MARK: - Presentation 层：只依赖协议

@MainActor
final class InspirationViewModel: ObservableObject {
    @Published private(set) var items: [Inspiration] = []
    @Published var keyword = ""
    @Published var errorMessage: String?

    private let repository: InspirationRepository

    init(repository: InspirationRepository) {
        self.repository = repository
    }

    var filteredItems: [Inspiration] {
        let q = keyword.trimmingCharacters(in: .whitespacesAndNewlines)
        let sorted = items.sorted { $0.updatedAt > $1.updatedAt }
        guard !q.isEmpty else { return sorted }
        return sorted.filter { $0.text.localizedCaseInsensitiveContains(q) }
    }

    var pendingCount: Int { items.filter { !$0.synced }.count }

    func load() async {
        do { items = try await repository.all() }
        catch { errorMessage = error.localizedDescription }
    }

    /// 离线优先：先写本地并标记未同步，再由外部同步服务在联网后补传
    func add(_ text: String) async {
        let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return }
        let item = Inspiration(id: UUID(), text: trimmed, updatedAt: Date(), synced: false)
        do {
            try await repository.save(item)
            items = try await repository.all()
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    func markSynced(_ item: Inspiration) async {
        var copy = item
        copy.synced = true
        do {
            try await repository.save(copy)
            items = try await repository.all()
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    func delete(_ item: Inspiration) async {
        do {
            try await repository.delete(id: item.id)
            items = try await repository.all()
        } catch {
            errorMessage = error.localizedDescription
        }
    }
}
