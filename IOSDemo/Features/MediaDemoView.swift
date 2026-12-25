//
//  MediaDemoView.swift
//  对应第 29 篇：AVPlayer、AVPlayerItem 状态观察、元数据与后台播放配置
//

import SwiftUI
import AVFoundation
import AVKit

struct MediaDemoView: View {
    // AVPlayer 在 iOS 4+ 标了 @MainActor，可用 @State 持有，避免 body 重组时反复新建
    @State private var player = AVPlayer()
    @State private var statusText = "未加载"
    @State private var subtitleText = "未读取字幕轨"
    @State private var showPlayer = false
    @State private var statusObservation: NSKeyValueObservation?

    let sampleURL = URL(string: "https://devstreaming-cdn.apple.com/videos/streaming/examples/img_bipbop_adv_example_ts/master.m3u8")!

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                Group {
                    Text("AVPlayer 状态观察").font(.headline)
                    Text(statusText).font(.subheadline).foregroundStyle(.secondary)
                    Text(subtitleText).font(.subheadline).foregroundStyle(.secondary)

                    Button("加载示例 HLS 流并观察状态") {
                        loadSample()
                    }
                    .buttonStyle(.borderedProminent)

                    Button("打开 AVKit 系统播放器") {
                        showPlayer = true
                    }
                    .buttonStyle(.bordered)
                    .disabled(player.currentItem == nil)
                }

                Group {
                    Text("后台播放检查清单").font(.headline)
                    Text("1. Background Modes 勾选 Audio, AirPlay, and Picture in Picture")
                    Text("2. AVAudioSession 设为 .playback 并 setActive(true)")
                    Text("3. MPNowPlayingSession 自动发布元数据并注册 play/pause 遥控指令")
                }
                .font(.footnote)
                .foregroundStyle(.secondary)
            }
            .padding()
        }
        .navigationTitle("AVFoundation 播放")
        .sheet(isPresented: $showPlayer) {
            VideoPlayer(player: player)
                .ignoresSafeArea()
        }
        .onDisappear { player.pause() }
    }

    private func loadSample() {
        let item = AVPlayerItem(url: sampleURL)
        // 点播流适当缩短前向缓冲目标，让起播更快
        item.preferredForwardBufferDuration = 10

        // 设置锁屏/控制中心展示的标题
        // 注意：iOS 16 SDK 把 AVMetadataItem.value 导成了方法，这里用 KVC 赋值兼容旧 SDK；
        // 新版 Xcode 也可以直接写 title.value = "..." as NSString
        let title = AVMutableMetadataItem()
        title.identifier = .commonIdentifierTitle
        title.setValue("iOS 入门到进阶 · 示例视频" as NSString, forKey: "value")
        title.extendedLanguageTag = "und"
        item.externalMetadata = [title]

        player.replaceCurrentItem(with: item)
        statusText = "正在加载..."

        // AVPlayerItem.status 是 KVO 属性：用 NSKeyValueObservation 观察，并保存起来便于释放
        statusObservation?.invalidate()
        statusObservation = item.observe(\.status, options: [.initial, .new]) { observed, _ in
            let message: String
            switch observed.status {
            case .readyToPlay: message = "readyToPlay：可以播放"
            case .failed: message = "failed：\(observed.error?.localizedDescription ?? "未知错误")"
            case .unknown: message = "unknown：仍在加载"
            @unknown default: message = "未知状态"
            }
            DispatchQueue.main.async {
                statusText = message
            }
        }

        Task {
            // iOS 16 起推荐异步加载轨道组，旧的同步属性已标记废弃
            let group = try? await item.asset.loadMediaSelectionGroup(for: .legible)
            let options = group?.options ?? []
            await MainActor.run {
                subtitleText = options.isEmpty
                    ? "该流未内嵌字幕轨（可用 select(_:in:) 切换）"
                    : "发现 \(options.count) 条字幕轨"
            }
        }
    }
}
