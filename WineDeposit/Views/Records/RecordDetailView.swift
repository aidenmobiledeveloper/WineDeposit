import SwiftData
import SwiftUI

struct RecordDetailView: View {
    @Environment(\.modelContext) private var modelContext
    @Bindable var record: WineRecord

    @State private var showsEdit = false
    @State private var showsAuthorization = false
    @State private var showsRedeemConfirmation = false
    @State private var showsRedeemEmployeeVerification = false
    @State private var verifiedRedeemEmployee: Employee?
    @State private var errorMessage: String?

    var body: some View {
        Form {
            Section("寄酒資料") {
                LabeledContent("客戶姓名", value: record.customerName)
                LabeledContent("酒品項", value: record.itemName)
                LabeledContent("數量", value: "\(record.quantity) 瓶")
                LabeledContent(
                    "寄酒日期",
                    value: record.date.formatted(date: .long, time: .omitted)
                )
                LabeledContent(
                    "到期日期",
                    value: record.expiryDate.formatted(date: .long, time: .omitted)
                )
                if record.isExpired && !record.isRedeemed {
                    StatusBadge(text: "已過期", color: .red)
                } else if record.isExpiringSoon && !record.isRedeemed {
                    StatusBadge(text: "7 天內到期", color: .orange)
                }
            }

            Section("操作履歷") {
                LabeledContent("經手員工", value: record.handler?.name ?? "已刪除員工")
                LabeledContent("員工編號", value: record.handler?.id ?? "—")
                if let redeemedAt = record.redeemedAt {
                    LabeledContent(
                        "核銷時間",
                        value: redeemedAt.formatted(date: .long, time: .shortened)
                    )
                    LabeledContent("核銷員工", value: record.redeemedByName ?? "—")
                } else {
                    Button("核銷此筆寄酒") {
                        showsRedeemConfirmation = true
                    }
                }
            }

            if let data = record.signatureData,
               let image = UIImage(data: data) {
                Section("員工簽名") {
                    Image(uiImage: image)
                        .resizable()
                        .scaledToFit()
                        .frame(maxHeight: 180)
                }
            }
        }
        .navigationTitle(record.customerName)
        .toolbar {
            if !record.isRedeemed {
                ToolbarItem(placement: .primaryAction) {
                    Button("編輯") {
                        if record.isExpired {
                            showsAuthorization = true
                        } else {
                            showsEdit = true
                        }
                    }
                }
            }
        }
        .sheet(isPresented: $showsEdit) {
            EditRecordView(record: record)
        }
        .sheet(isPresented: $showsAuthorization) {
            ManagerAuthenticationView(
                reason: "修改已過期寄酒需要店長授權"
            ) {
                showsEdit = true
            }
        }
        .sheet(
            isPresented: $showsRedeemEmployeeVerification,
            onDismiss: {
                guard let employee = verifiedRedeemEmployee else { return }
                verifiedRedeemEmployee = nil
                redeem(as: employee)
            }
        ) {
            EmployeePINVerificationView(
                reason: "請驗證本筆核銷的經手員工"
            ) { employee in
                verifiedRedeemEmployee = employee
            }
            .presentationDetents([.large])
        }
        .confirmationDialog(
            "確定核銷這筆寄酒？",
            isPresented: $showsRedeemConfirmation,
            titleVisibility: .visible
        ) {
            Button("確認核銷") {
                verifiedRedeemEmployee = nil
                showsRedeemEmployeeVerification = true
            }
            Button("取消", role: .cancel) {}
        } message: {
            Text("核銷會記錄目前登入員工與時間。")
        }
        .alert(
            "操作失敗",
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

    private func redeem(as employee: Employee) {
        record.redeemedAt = .now
        record.redeemedByEmployeeID = employee.id
        record.redeemedByName = employee.name
        do {
            try modelContext.save()
        } catch {
            errorMessage = error.localizedDescription
        }
    }
}

private struct EditRecordView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext
    @Bindable var record: WineRecord
    @State private var errorMessage: String?

    var body: some View {
        NavigationStack {
            Form {
                DatePicker("寄酒日期", selection: $record.date, displayedComponents: .date)
                TextField("客戶姓名", text: $record.customerName)
                WineItemPicker(selection: $record.itemName)
                Stepper("數量：\(record.quantity) 瓶", value: $record.quantity, in: 1...999)
            }
            .navigationTitle("編輯寄酒")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("取消") {
                        modelContext.rollback()
                        dismiss()
                    }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("儲存") {
                        do {
                            try modelContext.save()
                            dismiss()
                        } catch {
                            errorMessage = error.localizedDescription
                        }
                    }
                }
            }
            .alert(
                "無法儲存",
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
}
