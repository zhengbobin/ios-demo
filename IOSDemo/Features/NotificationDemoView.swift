//
//  NotificationDemoView.swift
//  对应第 31 篇：本地通知权限与调度、BGTaskScheduler 后台任务、实时活动可用性
//

import SwiftUI
import UserNotifications
import BackgroundTasks
#if canImport(ActivityKit)
import ActivityKit
#endif

struct NotificationDemoView: View {
    @State private var authStatus = "未检查"
    @State private var message = "点按钮体验本地通知（10 秒后触发）"
    @State private var backgroundStatus = "未提交"
    @State private var liveActivityStatus = "未检查"

    static let taskID = "com.internetdevstation.iosdemo.refresh"

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                Group {
                    Text("本地通知").font(.headline)
                    Text("授权状态：\(authStatus)").font(.subheadline).foregroundStyle(.secondary)
                    Text(message).font(.subheadline).foregroundStyle(.secondary)

                    HStack {
                        Button("请求通知权限") { Task { await requestPermission() } }
                        Button("10 秒后提醒") { Task { await schedule() } }
                        Button("取消") { cancel() }
                    }
                    .buttonStyle(.bordered)
                }

                Group {
                    Text("后台任务（BGTaskScheduler）").font(.headline)
                    Text(backgroundStatus).font(.subheadline).foregroundStyle(.secondary)
                    Button("提交一次后台刷新任务") { scheduleBackgroundRefresh() }
                        .buttonStyle(.bordered)
                    Text("任务 ID 需在 Info.plist 的 BGTaskSchedulerPermittedIdentifiers 中声明")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }

                Group {
                    Text("实时活动（ActivityKit，iOS 16.1+）").font(.headline)
                    Text(liveActivityStatus).font(.subheadline).foregroundStyle(.secondary)
                    Button("检查实时活动开关") { checkLiveActivities() }
                        .buttonStyle(.bordered)
                }
            }
            .padding()
            .task { await refreshStatus() }
        }
        .navigationTitle("通知与后台")
    }

    private func refreshStatus() async {
        let settings = await UNUserNotificationCenter.current().notificationSettings()
        await MainActor.run { authStatus = describe(settings.authorizationStatus) }
    }

    private func describe(_ status: UNAuthorizationStatus) -> String {
        switch status {
        case .authorized: return "已授权"
        case .denied: return "已拒绝（需去系统设置开启）"
        case .notDetermined: return "未决定"
        case .provisional: return "临时授权"
        case .ephemeral: return "临时（App Clip）"
        @unknown default: return "未知"
        }
    }

    private func requestPermission() async {
        let granted = (try? await UNUserNotificationCenter.current()
            .requestAuthorization(options: [.alert, .badge, .sound])) ?? false
        await MainActor.run {
            authStatus = granted ? "已授权" : "用户未授权"
            message = granted ? "可以调度本地通知了" : "没有权限，通知不会展示"
        }
    }

    private func schedule() async {
        let content = UNMutableNotificationContent()
        content.title = "iOS 入门到进阶"
        content.body = "这是一条本地通知，10 秒前由你手动调度"
        content.sound = .default

        let trigger = UNTimeIntervalNotificationTrigger(timeInterval: 10, repeats: false)
        let request = UNNotificationRequest(
            identifier: "demo.local.reminder",
            content: content,
            trigger: trigger
        )
        do {
            try await UNUserNotificationCenter.current().add(request)
            // 前台默认不弹横幅，这里提示用户可以回桌面等通知
            await MainActor.run { message = "已调度：identifier 相同会覆盖旧请求，10 秒后回桌面查看" }
        } catch {
            await MainActor.run { message = "调度失败：\(error.localizedDescription)" }
        }
    }

    private func cancel() {
        UNUserNotificationCenter.current()
            .removePendingNotificationRequests(withIdentifiers: ["demo.local.reminder"])
        message = "已取消未触发的通知"
    }

    /// 注册方法需在 App 启动早期调用；本例在首次进入页面时注册，仅用于演示
    private func scheduleBackgroundRefresh() {
        let registered = BGTaskScheduler.shared.register(
            forTaskWithIdentifier: Self.taskID, using: nil
        ) { task in
            // 真实任务是 BGAppRefreshTask，必须调用 setTaskCompleted 且只调一次
            task.setTaskCompleted(success: true)
        }

        let request = BGAppRefreshTaskRequest(identifier: Self.taskID)
        request.earliestBeginDate = Date(timeIntervalSinceNow: 15 * 60)
        do {
            try BGTaskScheduler.shared.submit(request)
            backgroundStatus = registered
                ? "已提交，最早 15 分钟后由系统调度"
                : "已提交（若重复注册会失败，真实 App 应在启动时注册一次）"
        } catch {
            backgroundStatus = "提交失败：\(error.localizedDescription)"
        }
    }

    private func checkLiveActivities() {
#if canImport(ActivityKit)
        if #available(iOS 16.1, *) {
            let info = ActivityAuthorizationInfo()
            liveActivityStatus = info.areActivitiesEnabled
                ? "用户允许本 App 启动实时活动"
                : "用户已在设置中关闭实时活动"
        } else {
            liveActivityStatus = "当前系统低于 iOS 16.1"
        }
#else
        liveActivityStatus = "当前 SDK 不包含 ActivityKit"
#endif
    }
}
