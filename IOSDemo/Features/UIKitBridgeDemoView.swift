//
//  UIKitBridgeDemoView.swift
//  对应第 18 篇：UIViewRepresentable、updateUIView 与 Coordinator 双向通信
//

import SwiftUI
import UIKit

/// 最简桥接：makeUIView 只创建一次，updateUIView 随 SwiftUI 状态同步
struct ActivityIndicator: UIViewRepresentable {
    let isAnimating: Bool

    func makeUIView(context: Context) -> UIActivityIndicatorView {
        let view = UIActivityIndicatorView(style: .medium)
        view.hidesWhenStopped = true
        return view
    }

    func updateUIView(_ uiView: UIActivityIndicatorView, context: Context) {
        if isAnimating {
            uiView.startAnimating()
        } else {
            uiView.stopAnimating()
        }
    }
}

/// 带回调的桥接：Coordinator 承接 UIPageControl 的 target-action，再写回 @Binding
struct PageDots: UIViewRepresentable {
    @Binding var currentPage: Int
    let pageCount: Int

    func makeCoordinator() -> Coordinator {
        Coordinator(currentPage: $currentPage)
    }

    func makeUIView(context: Context) -> UIPageControl {
        let control = UIPageControl()
        control.pageIndicatorTintColor = .systemGray3
        control.currentPageIndicatorTintColor = .systemBlue
        control.addTarget(context.coordinator,
                          action: #selector(Coordinator.changed(_:)),
                          for: .valueChanged)
        return control
    }

    func updateUIView(_ uiView: UIPageControl, context: Context) {
        uiView.numberOfPages = pageCount
        uiView.currentPage = currentPage
        // SwiftUI 重组可能带来新的 Binding，需要同步给 Coordinator
        context.coordinator.currentPage = $currentPage
    }

    final class Coordinator {
        var currentPage: Binding<Int>

        init(currentPage: Binding<Int>) {
            self.currentPage = currentPage
        }

        @objc func changed(_ sender: UIPageControl) {
            currentPage.wrappedValue = sender.currentPage
        }
    }
}

struct UIKitBridgeDemoView: View {
    @State private var isLoading = false
    @State private var page = 0

    var body: some View {
        List {
            Section("UIViewRepresentable 基础") {
                HStack {
                    ActivityIndicator(isAnimating: isLoading)
                    Text(isLoading ? "UIKit 菊花正在转" : "已停止")
                }
                Toggle("启动 UIActivityIndicatorView", isOn: $isLoading)
            }

            Section("Coordinator 双向通信") {
                Text("当前页：\(page + 1) / 3")
                PageDots(currentPage: $page, pageCount: 3)
                HStack {
                    Button("上一页") { page = max(0, page - 1) }
                    Button("下一页") { page = min(2, page + 1) }
                }
                .buttonStyle(.bordered)
            }
        }
        .navigationTitle("UIKit 互操作")
    }
}
