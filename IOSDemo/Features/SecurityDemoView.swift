//
//  SecurityDemoView.swift
//  对应第 32 篇：Keychain 读写、Face ID / Touch ID 本地验证、权限与合规说明
//
//  Keychain 在模拟器上也能真读写；生物识别在模拟器不可用，会走到"不支持"分支。
//

import SwiftUI
import LocalAuthentication

struct SecurityDemoView: View {
    @State private var inputToken = "demo-token-123"
    @State private var storedToken = "（尚未读取）"
    @State private var message = "点按钮体验 Keychain 增删改查"
    @State private var biometryStatus = "未检查"

    // KeychainStore 无状态，创建多个实例也没关系
    private let keychain = KeychainStore()

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                Group {
                    Text("Keychain 存取 Token").font(.headline)
                    TextField("输入要保存的 token", text: $inputToken)
                        .textFieldStyle(.roundedBorder)
                        .autocorrectionDisabled()
                        .textInputAutocapitalization(.never)

                    HStack {
                        Button("保存") { saveToken() }
                        Button("读取") { readToken() }
                        Button("删除") { deleteToken() }
                    }
                    .buttonStyle(.bordered)

                    Text("读取结果：\(storedToken)")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                    Text(message)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }

                Group {
                    Text("Face ID / Touch ID").font(.headline)
                    Text(biometryStatus).font(.subheadline).foregroundStyle(.secondary)
                    Button("检查可用性并验证") { Task { await authenticate() } }
                        .buttonStyle(.bordered)
                    Text("生物识别只证明设备持有者通过本地校验，不能替代服务端鉴权")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }

                Group {
                    Text("本 Demo 的安全基线").font(.headline)
                    Text("ATS 默认强制 HTTPS，没有全局关闭明文访问")
                    Text("Info.plist 已配置所需权限用途描述")
                    Text("发布前补充 PrivacyInfo.xcprivacy 并核对隐私标签")
                }
                .font(.footnote)
                .foregroundStyle(.secondary)
            }
            .padding()
        }
        .navigationTitle("安全与隐私")
    }

    private func saveToken() {
        do {
            try keychain.save(inputToken, for: "accessToken")
            message = "已写入 Keychain（可重复保存，内部走 update）"
        } catch {
            message = "写入失败：\(error.localizedDescription)"
        }
    }

    private func readToken() {
        do {
            storedToken = try keychain.read(for: "accessToken") ?? "（不存在）"
            message = "读取完成"
        } catch {
            message = "读取失败：\(error.localizedDescription)"
        }
    }

    private func deleteToken() {
        do {
            try keychain.delete(for: "accessToken")
            storedToken = "（已删除）"
            message = "删除完成，重复删除也不会报错"
        } catch {
            message = "删除失败：\(error.localizedDescription)"
        }
    }

    private func authenticate() async {
        let context = LAContext()
        var error: NSError?
        guard context.canEvaluatePolicy(.deviceOwnerAuthentication, error: &error) else {
            await MainActor.run {
                biometryStatus = "该设备不可用生物识别或未设置密码（模拟器属于这种情况）"
            }
            return
        }
        do {
            let ok = try await context.evaluatePolicy(
                .deviceOwnerAuthentication,
                localizedReason: "验证是你本人，以查看私密内容"
            )
            await MainActor.run { biometryStatus = ok ? "验证通过" : "验证未通过" }
        } catch {
            await MainActor.run { biometryStatus = "已取消或验证失败：\(error.localizedDescription)" }
        }
    }
}
