//
//  CustomDrawingDemoView.swift
//  对应第 20 篇：Shape + Path、Canvas 与 UIGraphicsImageRenderer
//

import SwiftUI

/// 1. Shape：实现 path(in:) 即可复用的几何形状
/// animatableData 让 phase 变化可以做插值动画，否则动画会直接跳到终点
struct WaveShape: Shape {
    var amplitude: CGFloat = 10
    var period: CGFloat = 120
    var phase: CGFloat = 0

    var animatableData: CGFloat {
        get { phase }
        set { phase = newValue }
    }

    func path(in rect: CGRect) -> Path {
        var path = Path()
        path.move(to: CGPoint(x: 0, y: rect.midY))
        let steps = 48
        for i in 1...steps {
            let x = rect.width * CGFloat(i) / CGFloat(steps)
            let y = rect.midY + sin((x + phase) / period * .pi * 2) * amplitude
            path.addLine(to: CGPoint(x: x, y: y))
        }
        return path
    }
}

/// 2. Canvas：在同一份 GraphicsContext 里画网格、渐变面积和折线
struct LineChart: View {
    let values: [Double]
    let maxValue: Double

    var body: some View {
        Canvas { context, size in
            let count = values.count
            guard count > 1, maxValue > 0 else { return }

            for row in 0..<4 {
                let y = size.height * CGFloat(row) / 3
                var line = Path()
                line.move(to: CGPoint(x: 0, y: y))
                line.addLine(to: CGPoint(x: size.width, y: y))
                context.stroke(line, with: .color(.gray.opacity(0.2)), lineWidth: 1)
            }

            let points: [CGPoint] = values.enumerated().map { idx, v in
                let x = size.width * CGFloat(idx) / CGFloat(count - 1)
                let y = size.height * (1 - CGFloat(v / maxValue))
                return CGPoint(x: x, y: y)
            }

            var area = Path()
            area.move(to: CGPoint(x: points[0].x, y: size.height))
            area.addLines(points)
            area.addLine(to: CGPoint(x: points.last!.x, y: size.height))
            area.closeSubpath()
            context.fill(area, with: .linearGradient(
                Gradient(colors: [.blue.opacity(0.35), .blue.opacity(0.02)]),
                startPoint: CGPoint(x: 0, y: 0),
                endPoint: CGPoint(x: 0, y: size.height)
            ))

            var line = Path()
            line.move(to: points[0])
            line.addLines(Array(points.dropFirst()))
            context.stroke(line, with: .color(.blue), lineWidth: 2.5)
        }
        .frame(height: 160)
    }
}

/// 3. UIGraphicsImageRenderer：需要导出真正图片时的现代 API
func renderBadge(text: String, size: CGSize) -> UIImage {
    let format = UIGraphicsImageRendererFormat()
    format.scale = UIScreen.main.scale
    format.opaque = false
    return UIGraphicsImageRenderer(size: size, format: format).image { ctx in
        let rect = CGRect(origin: .zero, size: size)
        UIColor.systemBlue.setFill()
        ctx.cgContext.fillEllipse(in: rect)
        let attrs: [NSAttributedString.Key: Any] = [
            .font: UIFont.boldSystemFont(ofSize: 18),
            .foregroundColor: UIColor.white
        ]
        let str = NSAttributedString(string: text, attributes: attrs)
        let s = str.size()
        str.draw(at: CGPoint(x: (size.width - s.width) / 2,
                             y: (size.height - s.height) / 2))
    }
}

struct CustomDrawingDemoView: View {
    @State private var phase: CGFloat = 0
    @State private var exportedImage: UIImage?

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: AppTheme.spacingM) {
                Text("Shape · 可动画路径").font(.headline)
                WaveShape(phase: phase)
                    .fill(.blue.opacity(0.35))
                    .frame(height: 90)
                    .onAppear {
                        withAnimation(.linear(duration: 3).repeatForever(autoreverses: false)) {
                            phase = 240
                        }
                    }

                Text("Canvas · 折线图").font(.headline)
                LineChart(values: [12, 28, 20, 45, 38, 60, 52, 75], maxValue: 80)
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(AppTheme.surface, in: RoundedRectangle(cornerRadius: AppTheme.radiusCard))

                Group {
                    Text("UIGraphicsImageRenderer · 导出图片").font(.headline)
                    HStack {
                        if let img = exportedImage {
                            Image(uiImage: img)
                        } else {
                            Text("点右侧按钮生成")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }
                        Spacer()
                        Button("生成徽章") {
                            exportedImage = renderBadge(text: "OK", size: CGSize(width: 90, height: 90))
                        }
                        .buttonStyle(.borderedProminent)
                    }
                }
            }
            .padding()
        }
        .navigationTitle("自定义绘制")
    }
}
