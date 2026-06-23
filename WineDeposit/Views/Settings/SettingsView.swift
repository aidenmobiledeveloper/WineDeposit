import SwiftData
import SwiftUI

struct SettingsView: View {
    @Query(sort: \WineRecord.date, order: .reverse) private var records: [WineRecord]

    @State private var exportURL: URL?
    @State private var newMasterPassword = ""
    @State private var confirmation = ""
    @State private var message: String?
    @State private var showsManagerAuthorization = false
    @State private var isManagerAuthorized = false

    var body: some View {
        Form {
            Section("iCloud 備份") {
                #if DEBUG
                Label("開發版本使用本機 SwiftData 儲存", systemImage: "externaldrive")
                Text("Personal Team 不支援 iCloud capability；Release 版本使用正式開發者團隊簽署後才會啟用 CloudKit 同步。")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                #else
                Label("SwiftData 已設定使用私人 CloudKit 資料庫", systemImage: "icloud")
                Text("同步時機由 iOS 管理；裝置需登入 iCloud，且 App 的 iCloud capability 必須使用正確 Container。")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                #endif
            }

            Section("手動 CSV 備份") {
                if isManagerAuthorized {
                    if let exportURL {
                        ShareLink(item: exportURL) {
                            Label("分享最新備份", systemImage: "square.and.arrow.up")
                        }
                    }
                    Button {
                        createExport()
                    } label: {
                        Label("產生 CSV（\(records.count) 筆）", systemImage: "tablecells")
                    }
                } else {
                    Label("CSV 匯出僅限店長", systemImage: "lock.fill")
                        .foregroundStyle(.secondary)
                    Button("驗證店長權限") {
                        showsManagerAuthorization = true
                    }
                }
            }

            Section("本地過期規則") {
                ForEach(ExpirationRuleEngine.rules, id: \.keyword) { rule in
                    LabeledContent(rule.keyword, value: "\(rule.days) 天")
                }
                LabeledContent("其他品項", value: "\(ExpirationRuleEngine.defaultDays) 天")
            }

            if isManagerAuthorized {
                Section("變更最高權限主密碼") {
                    SecureField("新主密碼（至少 8 個字元）", text: $newMasterPassword)
                    SecureField("再次輸入", text: $confirmation)
                    Button("更新主密碼") {
                        updateMasterPassword()
                    }
                    .disabled(
                        newMasterPassword.count < 8
                            || newMasterPassword != confirmation
                    )
                }
            }
        }
        .navigationTitle("設定與備份")
        .alert(
            "系統訊息",
            isPresented: Binding(
                get: { message != nil },
                set: { if !$0 { message = nil } }
            )
        ) {
            Button("好") { message = nil }
        } message: {
            Text(message ?? "")
        }
        .sheet(isPresented: $showsManagerAuthorization) {
            ManagerAuthenticationView(
                reason: "備份與系統設定需要店長授權"
            ) {
                isManagerAuthorized = true
            }
        }
    }

    private func createExport() {
        do {
            exportURL = try CSVExporter.export(records: records)
            message = "CSV 備份已產生，可點選「分享最新備份」以 AirDrop、郵件或檔案 App 匯出。"
        } catch {
            message = error.localizedDescription
        }
    }

    private func updateMasterPassword() {
        do {
            try MasterPasswordStore().set(newMasterPassword)
            newMasterPassword = ""
            confirmation = ""
            message = "主密碼已更新。"
        } catch {
            message = error.localizedDescription
        }
    }
}
