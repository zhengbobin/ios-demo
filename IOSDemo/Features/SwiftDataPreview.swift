//
//  SwiftDataPreview.swift
//  对应第 14 篇：SwiftData 需要 iOS 17+ / Xcode 15+ SDK
//  本 Demo 的部署目标是 iOS 16，用 canImport 隔离，升级 SDK 后即可直接编译运行
//

#if canImport(SwiftData)
import SwiftData
import SwiftUI

@available(iOS 17.0, *)
@Model
final class ReadingBook {
    var title: String
    var author: String
    var pageCount: Int = 0

    init(title: String, author: String, pageCount: Int = 0) {
        self.title = title
        self.author = author
        self.pageCount = pageCount
    }
}

@available(iOS 17.0, *)
struct SwiftDataDemoView: View {
    @Environment(\.modelContext) private var context
    @Query(sort: \ReadingBook.title) private var books: [ReadingBook]
    @State private var title = ""

    var body: some View {
        List {
            Section("新增一本（-modelContainer 已挂载）") {
                TextField("书名", text: $title)
                Button("保存") {
                    let book = ReadingBook(title: title, author: "示例作者")
                    context.insert(book)
                    title = ""
                }
                .disabled(title.isEmpty)
            }
            Section("已持久化 \(books.count) 本") {
                ForEach(books) { book in
                    HStack {
                        Text(book.title)
                        Spacer()
                        Button("删除", role: .destructive) { context.delete(book) }
                            .buttonStyle(.borderless)
                    }
                }
            }
        }
        .navigationTitle("SwiftData（iOS 17+）")
    }
}
#endif
