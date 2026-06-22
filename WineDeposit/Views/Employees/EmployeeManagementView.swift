import SwiftData
import SwiftUI

struct EmployeeManagementView: View {
    @EnvironmentObject private var session: SessionStore
    @Query(sort: \Employee.name) private var employees: [Employee]
    @State private var showsAddEmployee = false

    var body: some View {
        Group {
            if session.currentEmployee?.isManager == true {
                List(employees) { employee in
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
                    }
                    .padding(.vertical, 4)
                }
            } else {
                ContentUnavailableView(
                    "僅限店長",
                    systemImage: "lock.fill",
                    description: Text("請以店長帳號登入後管理員工。")
                )
            }
        }
        .navigationTitle("員工管理")
        .toolbar {
            if session.currentEmployee?.isManager == true {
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
            AddEmployeeView()
        }
    }
}

private struct AddEmployeeView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext
    @StateObject private var viewModel = EmployeeViewModel()
    @State private var errorMessage: String?

    var body: some View {
        NavigationStack {
            Form {
                TextField("員工編號", text: $viewModel.employeeID)
                    .textInputAutocapitalization(.characters)
                TextField("姓名", text: $viewModel.name)
                SecureField("4 位數 PIN", text: $viewModel.pin)
                    .keyboardType(.numberPad)
                    .onChange(of: viewModel.pin) { _, value in
                        viewModel.pin = String(value.filter(\.isNumber).prefix(4))
                    }
                Picker("角色", selection: $viewModel.role) {
                    ForEach(EmployeeRole.allCases) { role in
                        Text(role.displayName).tag(role)
                    }
                }
            }
            .navigationTitle("新增員工")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("取消") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("新增") {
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
                "無法新增",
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
