//
//  FormDemoView.swift
//  对应第 7 篇：Form、TextField、@FocusState、焦点跳转与输入校验
//

import SwiftUI

struct FormDemoView: View {
    @State private var phone = ""
    @State private var code = ""
    @State private var phoneError: String?
    @State private var submitted = false

    // 枚举描述所有可聚焦字段，避免写散落的 Bool
    private enum Field: Hashable { case phone, code }
    @FocusState private var focused: Field?

    var body: some View {
        Form {
            Section("登录信息") {
                TextField("手机号", text: $phone)
                    .keyboardType(.phonePad)
                    .textContentType(.telephoneNumber)
                    .autocorrectionDisabled()
                    .textInputAutocapitalization(.never)
                    .focused($focused, equals: .phone)
                    .submitLabel(.next)
                    .onSubmit { focused = .code }

                if let phoneError {
                    Text(phoneError).font(.caption).foregroundStyle(.red)
                }

                TextField("验证码", text: $code)
                    .keyboardType(.numberPad)
                    .textContentType(.oneTimeCode)
                    .focused($focused, equals: .code)
                    .submitLabel(.done)
                    .onSubmit { submit() }
            }

            Section {
                Button("提交") { submit() }
                    .disabled(phone.isEmpty || code.isEmpty)
            }

            if submitted {
                Section {
                    Text("校验通过，这里可以发起登录请求")
                        .foregroundStyle(.green)
                }
            }
        }
        .navigationTitle("表单与输入")
        // 键盘上方的工具条，提供一键收起键盘
        .toolbar {
            ToolbarItem(placement: .keyboard) {
                Button("完成") { focused = nil }
            }
        }
        .scrollDismissesKeyboard(.interactively)
    }

    private func submit() {
        focused = nil
        phoneError = phone.count == 11 ? nil : "请输入 11 位手机号"
        submitted = phoneError == nil && !code.isEmpty
    }
}
