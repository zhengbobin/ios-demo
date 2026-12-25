//
//  IOSDemoTests.swift
//  配套示例的单元测试（对应第 9、10、11、12、13 篇的工程约定）
//

import XCTest
@testable import IOSDemo

final class IOSDemoTests: XCTestCase {
    func testRouteParsingFromCustomScheme() {
        XCTAssertEqual(AppRoute(url: URL(string: "myapp://demo/layout")!), .layout)
        XCTAssertEqual(AppRoute(url: URL(string: "myapp://demo/config")!), .config)
        XCTAssertEqual(AppRoute(url: URL(string: "myapp://demo/concurrency")!), .concurrency)
        XCTAssertNil(AppRoute(url: URL(string: "myapp://demo/unknown")!))
        XCTAssertNil(AppRoute(url: URL(string: "https://example.com")!))
    }

    func testStoreFavoriteToggle() {
        let store = DemoStore()
        XCTAssertTrue(store.favoriteIDs.isEmpty)
        store.toggleFavorite(1)
        XCTAssertTrue(store.favoriteIDs.contains(1))
        store.toggleFavorite(1)
        XCTAssertFalse(store.favoriteIDs.contains(1))
    }

    /// 验证第 11、12 篇：Mock 打桩 + Codable + HTTP 状态错误分类
    func testAPIClientDecodesMockResponse() async throws {
        let config = URLSessionConfiguration.ephemeral
        config.protocolClasses = [DemoMockProtocol.self]
        let client = APIClient(configuration: config)
        let todos: [TodoItem] = try await client.send("todos")
        XCTAssertEqual(todos.count, 3)
        XCTAssertEqual(todos.first?.title, "学习 URLSession")
    }

    func testAPIClientClassifiesHTTPError() async {
        let config = URLSessionConfiguration.ephemeral
        config.protocolClasses = [DemoMockProtocol.self]
        let client = APIClient(configuration: config)
        do {
            let _: [TodoItem] = try await client.send("failure")
            XCTFail("应当抛出 HTTP 500 错误")
        } catch let error as APIError {
            XCTAssertEqual(error, .httpStatus(500))
        } catch {
            XCTFail("错误类型应为 APIError，实际为 \(error)")
        }
    }

    func testAPIClientClassifiesDecodingError() async {
        let config = URLSessionConfiguration.ephemeral
        config.protocolClasses = [DemoMockProtocol.self]
        let client = APIClient(configuration: config)
        do {
            let _: [TodoItem] = try await client.send("badjson")
            XCTFail("应当抛出解码错误")
        } catch let error as APIError {
            if case .decoding = error {
                XCTAssertTrue(true)
            } else {
                XCTFail("应归类为 .decoding，实际为 \(error)")
            }
        } catch {
            XCTFail("错误类型应为 APIError，实际为 \(error)")
        }
    }

    /// 验证第 13 篇：Codable 文件原子写入与读回
    func testFileStoreRoundTrip() throws {
        let dir = FileManager.default.temporaryDirectory
            .appendingPathComponent("IOSDemoTests-\(UUID().uuidString)", isDirectory: true)
        try FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)
        defer { try? FileManager.default.removeItem(at: dir) }

        let store = NoteFileStore(fileURL: dir.appendingPathComponent("notes.json"))
        XCTAssertTrue(try store.loadNotes().isEmpty)
        let notes = [DemoNote(text: "第一条"), DemoNote(text: "第二条")]
        try store.saveNotes(notes)
        let loaded = try store.loadNotes()
        XCTAssertEqual(loaded.map(\.text), ["第一条", "第二条"])
        XCTAssertEqual(loaded.first?.id, notes.first?.id)
    }

    func testInMemoryStore() throws {
        let store = InMemoryNoteStore()
        let note = DemoNote(text: "内存测试")
        try store.saveNotes([note])
        XCTAssertEqual(try store.loadNotes(), [note])
    }

    // MARK: - 高级工程阶段（第 20-28 篇）

    /// 第 21、22、28 篇：依赖注入 + Stub 替身让 ViewModel 可独立测试
    @MainActor
    func testCounterViewModelWithStubRepository() async {
        let stub = StubCounterRepository(value: 5)
        let vm = CounterViewModel(repository: stub)

        await vm.load()
        XCTAssertEqual(vm.value, 5)

        await vm.increment()
        XCTAssertEqual(vm.value, 6)
        XCTAssertEqual(stub.saveCallCount, 1)
        XCTAssertEqual(stub.value, 6)
    }

    /// 第 28 篇：纯业务逻辑的边界条件测试
    func testPriceCalculator() throws {
        let calc = AppContainer.shared.priceCalculator
        for (discount, expected) in [(0.0, 100.0), (0.2, 80.0), (1.0, 0.0)] {
            XCTAssertEqual(try calc.price(base: 100, discount: discount), expected)
        }
        XCTAssertThrowsError(try calc.price(base: 100, discount: 1.5)) { error in
            XCTAssertEqual(error as? PriceCalculator.CalculationError, .invalidDiscount)
        }
    }

    /// 第 23 篇：路由 Codable 与导航栈操作
    @MainActor
    func testRouterPushPopAndCodableSnapshot() throws {
        let router = AppRouter()
        XCTAssertEqual(router.path.count, 0)

        router.push(.drawing)
        router.push(.navigation)
        XCTAssertEqual(router.path.count, 2)
        let snapshot = try XCTUnwrap(router.encodedSnapshot())
        XCTAssertGreaterThan(snapshot.count, 0)

        router.pop()
        XCTAssertEqual(router.path.count, 1)
        router.popToRoot()
        XCTAssertEqual(router.path.count, 0)

        let encoded = try JSONEncoder().encode(AppRoute.designSystem)
        let decoded = try JSONDecoder().decode(AppRoute.self, from: encoded)
        XCTAssertEqual(decoded, .designSystem)
    }

    func testNewDeepLinkRoutes() {
        XCTAssertEqual(AppRoute(url: URL(string: "myapp://demo/drawing")!), .drawing)
        XCTAssertEqual(AppRoute(url: URL(string: "myapp://demo/di")!), .di)
        XCTAssertEqual(AppRoute(url: URL(string: "myapp://demo/design")!), .designSystem)
        XCTAssertEqual(AppRoute(url: URL(string: "myapp://demo/monitoring")!), .monitoring)
    }

    /// 第 26 篇：weak delegate 打破引用循环后对象能正常释放
    func testWeakDelegateDoesNotRetainParent() {
        weak var weakParent: ArcParent?
        do {
            let parent = ArcParent()
            let child = ArcWeakChild()
            parent.weakChild = child
            child.delegate = parent
            weakParent = parent
            XCTAssertNotNil(child.delegate)
        }
        XCTAssertNil(weakParent, "weak delegate 不应延长 Parent 生命周期")

        // 对照：Parent 持有 Child 且 Child 强引用 Parent，形成循环
        weak var leakingParent: ArcParent?
        do {
            let parent = ArcParent()
            let child = ArcStrongChild()
            parent.strongChild = child
            child.delegate = parent
            leakingParent = parent
            XCTAssertNotNil(child.delegate)
        }
        XCTAssertNotNil(leakingParent, "强引用 delegate 形成引用循环")
    }
}

// MARK: - 第 26 篇引用循环测试辅助类型

private protocol ArcDelegate: AnyObject {}

private final class ArcParent: ArcDelegate {
    var weakChild: ArcWeakChild?
    var strongChild: ArcStrongChild?
}

private final class ArcWeakChild {
    weak var delegate: ArcDelegate?
}

private final class ArcStrongChild {
    var delegate: ArcDelegate?
}

// MARK: - 第 29-36 篇（专家与生态）相关测试

final class ExpertChapterTests: XCTestCase {
    /// 第 33 篇：指数退避按 2^n 增长并在上限处封顶
    func testBackoffGrowsAndCaps() {
        XCTAssertEqual(BackoffCalculator.delay(retry: 0), 1.0, accuracy: 0.0001)
        XCTAssertEqual(BackoffCalculator.delay(retry: 1), 2.0, accuracy: 0.0001)
        XCTAssertEqual(BackoffCalculator.delay(retry: 2), 4.0, accuracy: 0.0001)
        // cap = 5，即使 retry 很大也停在 32 秒
        XCTAssertEqual(BackoffCalculator.delay(retry: 10), 32.0, accuracy: 0.0001)
        XCTAssertEqual(BackoffCalculator.previewSequence().count, 6)
    }

    /// 第 32 篇：Keychain 增、读、改、删全链路（模拟器同样支持）
    /// 注意：未签名的模拟器构建缺少 keychain entitlement，会返回 -34018，此时跳过而不是误报失败
    func testKeychainSaveReadUpdateDelete() throws {
        let store = KeychainStore(service: "com.internetdevstation.iosdemo.tests")
        let account = "unit-test-token"
        try? store.delete(for: account)

        do {
            try store.save("token-v1", for: account)
        } catch KeychainError.status(let code) where code == -34018 {
            throw XCTSkip("当前构建未启用代码签名，模拟器 Keychain 返回 errSecMissingEntitlement(-34018)")
        }

        XCTAssertEqual(try store.read(for: account), "token-v1")
        // 重复保存走 update 分支，不应抛 errSecDuplicateItem
        try store.save("token-v2", for: account)
        XCTAssertEqual(try store.read(for: account), "token-v2")
        try store.delete(for: account)
        XCTAssertNil(try store.read(for: account))
        // 再删一次也不应抛错
        XCTAssertNoThrow(try store.delete(for: account))
    }

    func testExpertDeepLinkRoutes() {
        XCTAssertEqual(AppRoute(url: URL(string: "myapp://demo/media")!), .media)
        XCTAssertEqual(AppRoute(url: URL(string: "myapp://demo/security")!), .security)
        XCTAssertEqual(AppRoute(url: URL(string: "myapp://demo/practice")!), .practice)
    }

    /// 第 36 篇：离线优先流程——新增后为待同步，标记后同步完成，支持搜索与删除
    @MainActor
    func testInspirationOfflineFirstFlow() async throws {
        let repo = InMemoryInspirationRepository()
        let vm = InspirationViewModel(repository: repo)

        await vm.add("  记录一条灵感  ")
        await vm.add("")
        XCTAssertEqual(vm.items.count, 1, "空字符串不应写入")
        XCTAssertEqual(vm.items.first?.text, "记录一条灵感")
        XCTAssertEqual(vm.pendingCount, 1, "新增后默认是待同步")

        await vm.markSynced(vm.items[0])
        XCTAssertEqual(vm.pendingCount, 0)

        await vm.add("第二条")
        vm.keyword = "第二"
        XCTAssertEqual(vm.filteredItems.count, 1)
        vm.keyword = ""

        let first = vm.items[0]
        await vm.delete(first)
        XCTAssertEqual(vm.items.count, 1)
    }

    /// 第 36 篇：文件仓库的保存、更新、读取、删除与原子写
    func testInspirationFileStoreRoundTrip() async throws {
        let url = FileManager.default.temporaryDirectory
            .appendingPathComponent("inspiration-\(UUID().uuidString).json")
        defer { try? FileManager.default.removeItem(at: url) }

        let store = InspirationFileStore(fileURL: url)
        let item = Inspiration(id: UUID(), text: "文件持久化", updatedAt: Date(), synced: false)
        try await store.save(item)
        let saved = try await store.all()
        XCTAssertEqual(saved, [item])

        var updated = item
        updated.synced = true
        try await store.save(updated)
        let afterUpdate = try await store.all()
        XCTAssertEqual(afterUpdate.first?.synced, true)
        XCTAssertEqual(afterUpdate.count, 1, "同 id 保存应覆盖而不是追加")

        try await store.delete(id: item.id)
        let afterDelete = try await store.all()
        XCTAssertTrue(afterDelete.isEmpty)
    }
}

/// 内存仓库：验证 ViewModel 只依赖协议，不依赖真实文件
private final class InMemoryInspirationRepository: InspirationRepository {
    private var storage: [Inspiration] = []

    func all() async throws -> [Inspiration] { storage }

    func save(_ item: Inspiration) async throws {
        if let idx = storage.firstIndex(where: { $0.id == item.id }) {
            storage[idx] = item
        } else {
            storage.append(item)
        }
    }

    func delete(id: UUID) async throws {
        storage.removeAll { $0.id == id }
    }
}
