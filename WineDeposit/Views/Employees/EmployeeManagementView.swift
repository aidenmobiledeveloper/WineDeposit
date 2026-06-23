import SwiftData
import SwiftUI

struct EmployeeManagementView: View {
    @Query(sort: \Employee.name) private var employees: [Employee]
    @State private var showsAddEmployee = false
    @State private var editingEmployee: Employee?
    @State private var showsManagerAuthorization = false
    @State private var isManagerAuthorized = false

    var body: some View {
        Group {
            if isManagerAuthorized {
                List(employees) { employee in
                    Button {
                        editingEmployee = employee
                    } label: {
                        HStack(spacing: 14) {
                            EmployeeAvatar(employee: employee, size: 44)
                            VStack(alignment: .leading, spacing: 3) {
                                Text(employee.name).font(.headline)
                                Text(employee.id).foregroundStyle(.secondary)
                            }
                            Spacer()
                            StatusBadge(
                                text: employee.role.displayName,
                                color: employee.isManager ? .purple : .blue
                            )
                            Image(systemName: "chevron.right")
                                .font(.caption.bold())
                                .foregroundStyle(.tertiary)
                        }
                        .padding(.vertical, 4)
                    }
                    .buttonStyle(.plain)
                }
            } else {
                VStack(spacing: 18) {
                    ContentUnavailableView(
                        "僅限店長",
                        systemImage: "lock.fill",
                        description: Text("管理員工前請先完成店長權限驗證。")
                    )
                    Button("驗證店長權限") {
                        showsManagerAuthorization = true
                    }
                    .buttonStyle(.borderedProminent)
                }
            }
        }
        .navigationTitle("員工管理")
        .toolbar {
            if isManagerAuthorized {
                ToolbarItem(placement: .primaryAction) {
                    Button {
                        showsAddEmployee = true
                    } label: {
                        Label("新增員工", systemImage: "person.badge.plus")
                    }
                }
            }
        }
        .sheet(isPresented: $showsAddEmployee) {
            EmployeeEditorView()
        }
        .sheet(item: $editingEmployee) { employee in
            EmployeeEditorView(employee: employee)
        }
        .sheet(isPresented: $showsManagerAuthorization) {
            ManagerAuthenticationView(
                reason: "管理員工需要店長授權"
            ) {
                isManagerAuthorized = true
            }
        }
    }
}

private struct EmployeeEditorView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext
    @StateObject private var viewModel: EmployeeViewModel
    @State private var errorMessage: String?

    init(employee: Employee? = nil) {
        _viewModel = StateObject(
            wrappedValue: EmployeeViewModel(employee: employee)
        )
    }

    var body: some View {
        NavigationStack {
            Form {
                TextField("員工編號", text: $viewModel.employeeID)
                    .textInputAutocapitalization(.characters)
                TextField("姓名", text: $viewModel.name)
                SecureField(
                    viewModel.isEditing ? "新 PIN（留白則不變）" : "4 位數 PIN",
                    text: $viewModel.pin
                )
                    .keyboardType(.numberPad)
                    .onChange(of: viewModel.pin) { _, value in
                        viewModel.pin = String(value.filter(\.isNumber).prefix(4))
                    }
                Picker("層級", selection: $viewModel.role) {
                    ForEach(EmployeeRole.allCases) { role in
                        Text(role.displayName).tag(role)
                    }
                }
                Section("員工簽名") {
                    SignaturePad(signatureData: $viewModel.signatureData)
                        .frame(minHeight: 220)
                }
            }
            .navigationTitle(viewModel.isEditing ? "編輯員工" : "新增員工")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("取消") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button(viewModel.isEditing ? "儲存" : "新增") {
                        do {
                            try viewModel.save(context: modelContext)
                            dismiss()
                        } catch {
                            errorMessage = error.localizedDescription
                        }
                    }
                    .disabled(!viewModel.isValid)
                }
            }
            .alert(
                viewModel.isEditing ? "無法儲存" : "無法新增",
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
