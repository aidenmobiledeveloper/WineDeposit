import SwiftUI

struct ManagerAuthenticationView: View {
    @Environment(\.dismiss) private var dismiss
    @EnvironmentObject private var session: SessionStore

    let reason: String
    let onAuthorized: () -> Void

    @State private var masterPassword = ""
    @State private var errorMessage: String?

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    Label("店長權限驗證", systemImage: "lock.shield")
                        .font(.title3.bold())
                    Text(reason).foregroundStyle(.secondary)
                }

                Section {
                    Button {
                        authenticateBiometrics()
                    } label: {
                        Label("使用 Face ID／Touch ID", systemImage: "faceid")
                    }
                }

                Section("或輸入主密碼") {
                    SecureField("主密碼", text: $masterPassword)
                    Button("驗證主密碼") {
                        guard let employee = session.currentEmployee,
                              employee.isManager else {
                            errorMessage = AuthorizationError.managerRequired.localizedDescription
                            return
                        }
                        if MasterPasswordStore().verify(masterPassword) {
                            complete()
                        } else {
                            errorMessage = "主密碼不正確。"
                        }
                    }
                    .disabled(masterPassword.isEmpty)
                }
            }
            .navigationTitle("敏感操作")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("取消") { dismiss() }
                }
            }
            .alert(
                "驗證失敗",
                isPresented: Binding(
                    get: { errorMessage != nil },
                    set: { if !$0 { errorMessage = nil } }
                )
            ) {
                Button("好") { errorMessage = nil }
            } message: {
                Text(errorMessage ?? "")
            }
        }
    }

    private func authenticateBiometrics() {
        guard let employee = session.currentEmployee else { return }
        Task {
            do {
                try await ManagerAuthorizationService().authenticate(
                    employee: employee,
                    reason: reason
                )
                complete()
            } catch {
                errorMessage = error.localizedDescription
            }
        }
    }

    private func complete() {
        dismiss()
        Task { @MainActor in
            onAuthorized()
        }
    }
}
