import SwiftData
import SwiftUI

struct AddRecordView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext
    @StateObject private var viewModel = AddRecordViewModel()
    @State private var showsScanner = false
    @State private var showsEmployeeVerification = false
    @State private var verifiedEmployee: Employee?
    @State private var errorMessage: String?
    @State private var isSaving = false

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    Button {
                        showsScanner = true
                    } label: {
                        Label("掃描紙本單據", systemImage: "text.viewfinder")
                    }
                }

                Section("寄酒資料") {
                    DatePicker("寄酒日期", selection: $viewModel.date, displayedComponents: .date)
                    LabeledField(
                        title: "客戶姓名",
                        text: $viewModel.customerName,
                        needsReview: viewModel.needsCustomerReview
                    )
                    WineItemPicker(
                        selection: Binding(
                            get: { viewModel.itemName },
                            set: {
                                viewModel.itemName = $0
                                viewModel.needsItemReview = false
                            }
                        ),
                        needsReview: viewModel.needsItemReview
                    )
                    Stepper("數量：\(viewModel.quantity) 瓶", value: $viewModel.quantity, in: 1...999)
                }

                if !viewModel.canSave {
                    Section {
                        Label("客戶、品項及數量皆為必填。", systemImage: "info.circle")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                }
            }
            .navigationTitle("新增寄酒")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("取消") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("儲存") {
                        verifiedEmployee = nil
                        showsEmployeeVerification = true
                    }
                        .disabled(!viewModel.canSave || isSaving)
                }
            }
            .interactiveDismissDisabled(isSaving)
            .sheet(isPresented: $showsScanner) {
                ScannerView { result in
                    viewModel.apply(scanResult: result)
                }
            }
            .sheet(
                isPresented: $showsEmployeeVerification,
                onDismiss: {
                    guard let employee = verifiedEmployee else { return }
                    verifiedEmployee = nil
                    save(as: employee)
                }
            ) {
                EmployeePINVerificationView(
                    reason: "請驗證本筆寄酒的經手員工"
                ) { employee in
                    verifiedEmployee = employee
                }
                .presentationDetents([.large])
            }
            .alert(
                "請人工確認",
                isPresented: Binding(
                    get: { viewModel.alertMessage != nil },
                    set: { if !$0 { viewModel.alertMessage = nil } }
                )
            ) {
                Button("好") { viewModel.alertMessage = nil }
            } message: {
                Text(viewModel.alertMessage ?? "")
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

    private func save(as employee: Employee) {
        guard !isSaving,
              viewModel.canSave else { return }
        isSaving = true

        do {
            try viewModel.save(context: modelContext, employee: employee)
            Task { @MainActor in
                await Task.yield()
                dismiss()
            }
        } catch {
            isSaving = false
            errorMessage = error.localizedDescription
        }
    }
}

private struct LabeledField: View {
    let title: String
    @Binding var text: String
    let needsReview: Bool

    var body: some View {
        HStack {
            TextField(title, text: $text)
            if needsReview {
                Image(systemName: "exclamationmark.triangle.fill")
                    .foregroundStyle(.orange)
                    .accessibilityLabel("需要人工確認")
            }
        }
    }
}
