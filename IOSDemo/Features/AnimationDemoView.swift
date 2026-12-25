//
//  AnimationDemoView.swift
//  对应第 19 篇：显式/隐式动画、DragGesture + @GestureState、matchedGeometryEffect
//

import SwiftUI

struct AnimationDemoView: View {
    @Namespace private var namespace
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    @State private var expanded = false
    @State private var cardOffset: CGSize = .zero
    @GestureState private var dragOffset: CGSize = .zero

    private func animate(_ change: @escaping () -> Void) {
        if reduceMotion {
            change()
        } else {
            withAnimation(.spring(response: 0.35, dampingFraction: 0.75), change)
        }
    }

    var body: some View {
        List {
            Section("共享元素转场 matchedGeometryEffect") {
                ZStack {
                    if expanded {
                        RoundedRectangle(cornerRadius: 24)
                            .fill(.orange)
                            .frame(width: 260, height: 200)
                            .overlay(Text("点击收起").foregroundStyle(.white))
                            .matchedGeometryEffect(id: "card", in: namespace)
                            .onTapGesture { animate { expanded = false } }
                    } else {
                        RoundedRectangle(cornerRadius: 12)
                            .fill(.orange)
                            .frame(width: 100, height: 100)
                            .overlay(Text("展开").foregroundStyle(.white))
                            .matchedGeometryEffect(id: "card", in: namespace)
                            .onTapGesture { animate { expanded = true } }
                    }
                }
                .frame(maxWidth: .infinity, minHeight: 230)

                Button(expanded ? "收起卡片" : "展开卡片") {
                    animate { expanded.toggle() }
                }
            }

            Section("隐式动画：animation(_:value:)") {
                RoundedRectangle(cornerRadius: 12)
                    .fill(.blue.opacity(0.75))
                    .frame(height: expanded ? 90 : 36)
                    .animation(.easeInOut(duration: 0.25), value: expanded)
                Text("高度随上方卡片状态变化，只监听 expanded")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }

            Section("DragGesture + @GestureState") {
                let drag = DragGesture(minimumDistance: 5)
                    .updating($dragOffset) { value, state, _ in
                        state = value.translation
                    }
                    .onEnded { value in
                        animate {
                            cardOffset = value.translation.width > 60
                                ? CGSize(width: 100, height: 0)
                                : .zero
                        }
                    }

                RoundedRectangle(cornerRadius: 12)
                    .fill(.teal)
                    .frame(width: 130, height: 56)
                    .overlay(Text("拖我").foregroundStyle(.white))
                    .offset(x: cardOffset.width + dragOffset.width,
                            y: cardOffset.height + dragOffset.height)
                    .gesture(drag)

                Button("重置位置") { animate { cardOffset = .zero } }
            }
        }
        .navigationTitle("手势与动画")
    }
}
