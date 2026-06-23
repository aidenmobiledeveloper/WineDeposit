import SwiftData
import SwiftUI

struct InitialSetupView: View {
    @Environment(\.modelContext) private var modelContext

    @State private var employeeID = "M001"
    @State private var name = ""
    @State private var pin = ""
    @State private var signatureData: Data?
    @State private var masterPassword = ""
    @State private var errorMessage: String?

    private var canCreate: Bool {
        !name.trimmingCharacters(in: .whitespaces).isEmpty
            && pin.count == 4
            && pin.allSatisfy(\.isNumber)
            && signatureData != nil
            && masterPassword.count >= 8
    }

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    Label("第一次使用", systemImage: "wineglass")
                        .font(.title2.bold())
                    Text("建立第一位店長。之後可由店長新增其他員工。")
                        .foregroundStyle(.secondary)
                }

                Section("店長資料") {
                    TextField("員工編號", text: $employeeID)
                        .textInputAutocapitalization(.characters)
                    TextField("姓名", text: $name)
                    SecureField("4 位數 PIN", text: $pin)
                        .keyboardType(.numberPad)
                        .onChange(of: pin) { _, value in
                            pin = String(value.filter(\.isNumber).prefix(4))
                        }
                }

                Section("店長簽名") {
                    SignaturePad(signatureData: $signatureData)
                        .frame(minHeight: 220)
                }

                Section("最高權限主密碼") {
                    SecureField("至少 8 個字元", text: $masterPassword)
                    Text("主密碼雜湊後儲存於本機 Keychain，供無法使用生物辨識時覆核。")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }

                Button("建立系統") {
                    createManager()
                }
                .disabled(!canCreate)
            }
            .frame(maxWidth: 620)
            .navigationTitle("寄酒管理設定")
            .alert(
                "設定失敗",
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

    private func createManager() {
        let manager = Employee(
            id: employeeID.trimmingCharacters(in: .whitespaces).uppercased(),
            name: name.trimmingCharacters(in: .whitespaces),
            passwordHash: PasswordHasher.hash(pin),
            signatureData: signatureData,
            role: .manager
        )

        do {
            try MasterPasswordStore().set(masterPassword)
            modelContext.insert(manager)
            try modelContext.save()
        } catch {
            errorMessage = error.localizedDescription
        }
    }
}
