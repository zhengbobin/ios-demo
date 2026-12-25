//
//  CameraFilterDemoView.swift
//  对应第 30 篇：PhotosPicker 选图、Core Image 滤镜链、相机权限检查
//
//  模拟器没有摄像头，这里不直接启动 AVCaptureSession，
//  而是演示权限状态查询与滤镜流水线；真机上把拍照按钮接到 AVCapturePhotoOutput 即可。
//

import SwiftUI
import AVFoundation
import CoreImage
import CoreImage.CIFilterBuiltins
import PhotosUI

struct CameraFilterDemoView: View {
    @State private var pickerItem: PhotosPickerItem?
    @State private var original: UIImage?
    @State private var filtered: UIImage?
    @State private var cameraStatus = "未检查"
    @State private var intensity: Double = 0.8

    // CIContext 创建开销大，整个视图只建一次（在 init 里赋值，@State 持有引用）
    private let context = CIContext(options: [.useSoftwareRenderer: false])

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                Group {
                    Text("Core Image 滤镜链").font(.headline)
                    PhotosPicker(selection: $pickerItem, matching: .images) {
                        Label("从相册选一张图", systemImage: "photo")
                    }
                    .buttonStyle(.borderedProminent)

                    if let image = filtered ?? original {
                        Image(uiImage: image)
                            .resizable()
                            .scaledToFit()
                            .frame(maxHeight: 240)
                            .clipShape(RoundedRectangle(cornerRadius: 12))
                    }

                    Slider(value: $intensity, in: 0...1) {
                        Text("滤镜强度")
                    }
                    Text("强度：\(String(format: "%.2f", intensity))")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }

                Group {
                    Text("相机权限（AVCaptureSession）").font(.headline)
                    Text(cameraStatus).font(.subheadline).foregroundStyle(.secondary)
                    Button("检查相机授权") { checkCamera() }
                        .buttonStyle(.bordered)
                }
            }
            .padding()
        }
        .navigationTitle("相机与图像处理")
        .onChange(of: pickerItem) { item in
            guard let item else { return }
            Task { await loadAndFilter(item) }
        }
        .onChange(of: intensity) { value in
            guard let original else { return }
            filtered = applyChain(to: original, intensity: Float(value))
        }
    }

    private func checkCamera() {
        switch AVCaptureDevice.authorizationStatus(for: .video) {
        case .authorized: cameraStatus = "已授权，可创建 AVCaptureSession"
        case .notDetermined:
            Task {
                let granted = await AVCaptureDevice.requestAccess(for: .video)
                await MainActor.run {
                    cameraStatus = granted ? "刚刚授权成功" : "用户拒绝了相机权限"
                }
            }
        case .denied: cameraStatus = "已拒绝，请到系统设置中开启"
        case .restricted: cameraStatus = "受系统限制，无法使用相机"
        @unknown default: cameraStatus = "未知状态"
        }
    }

    @MainActor
    private func loadAndFilter(_ item: PhotosPickerItem) async {
        // 用 Data 接收再解码成 UIImage，兼容性最好
        guard let data = try? await item.loadTransferable(type: Data.self),
              let image = UIImage(data: data) else { return }
        original = image
        filtered = applyChain(to: image, intensity: Float(intensity))
    }

    /// 连续叠加 sepia + vignette，最后只渲染一次
    private func applyChain(to image: UIImage, intensity: Float) -> UIImage? {
        guard let input = CIImage(image: image) else { return nil }

        let sepia = CIFilter.sepiaTone()
        sepia.inputImage = input
        sepia.intensity = intensity

        let vignette = CIFilter.vignette()
        vignette.inputImage = sepia.outputImage
        vignette.intensity = 0.4

        guard let output = vignette.outputImage,
              let cgImage = context.createCGImage(output, from: output.extent) else {
            return nil
        }
        return UIImage(cgImage: cgImage, scale: image.scale, orientation: image.imageOrientation)
    }
}
