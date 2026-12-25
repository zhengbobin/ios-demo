//
//  LifecycleDemoView.swift
//  对应第 8 篇：scenePhase 与后台任务说明
//

import SwiftUI

struct LifecycleDemoView: View {
    @Environment(\.scenePhase) private var scenePhase
    @EnvironmentObject var store: DemoStore

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("当前场景状态").font(.headline)
            Text(store.lastScenePhaseDescription)
                .padding()
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(.quaternary, in: RoundedRectangle(cornerRadius: 10))

            Text("本机直接读取").font(.headline)
            Text(String(describing: scenePhase))
                .font(.footnote.monospaced())
                .foregroundStyle(.secondary)

            Divider()

            Text("后台任务接入要点").font(.headline)
            VStack(alignment: .leading, spacing: 8) {
                Text("1. 在 Info.plist 的 UIBackgroundModes 声明所需能力")
                Text("2. 在 BGTaskSchedulerPermittedIdentifiers 登记任务标识")
                Text("3. 启动时 BGTaskScheduler.shared.register 注册回调")
                Text("4. 回调结束前调用 setTaskCompleted(success:) 并调度下一次")
            }
            .font(.footnote)
            .foregroundStyle(.secondary)

            Spacer()
        }
        .padding()
        .navigationTitle("生命周期与后台")
    }
}
