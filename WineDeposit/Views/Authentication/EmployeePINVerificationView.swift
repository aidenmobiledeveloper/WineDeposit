import SwiftData
import SwiftUI

struct EmployeePINVerificationView: View {
    @Environment(\.dismiss) private var dismiss
    @Query(sort: \Employee.name) private var employees: [Employee]

    let reason: String
    let initialEmployeeID: String?
    let onVerified: (Employee) -> Void

    @State private var selectedEmployeeID: String
    @State private var pin = ""
    @State private var isIncorrect = false

    private let numbers = [
        "1", "2", "3",
        "4", "5", "6",
        "7", "8", "9",
        "", "0", "delete.left"
    ]

    init(
        reason: String,
        initialEmployeeID: String? = nil,
        onVerified: @escaping (Employee) -> Void
    ) {
        self.reason = reason
        self.initialEmployeeID = initialEmployeeID
        self.onVerified = onVerified
        _selectedEmployeeID = State(initialValue: initialEmployeeID ?? "")
    }

    private var selectedEmployee: Employee? {
        employees.first { $0.id == selectedEmployeeID }
    }

    var body: some View {
        NavigationStack {
            VStack(spacing: 22) {
                VStack(spacing: 6) {
                    Label("員工簽核", systemImage: "person.badge.key")
                        .font(.title2.bold())
                    Text(reason)
                        .foregroundStyle(.secondary)
                }

                Picker("經手員工", selection: $selectedEmployeeID) {
                    ForEach(employees) { employee in
                        Text("\(employee.name)（\(employee.id)）")
                            .tag(employee.id)
                    }
                }
                .pickerStyle(.menu)
                .onChange(of: selectedEmployeeID) { _, _ in
                    resetPIN()
                }

                if let employee = selectedEmployee {
                    EmployeeAvatar(employee: employee, size: 58)
                    Text(employee.name)
                        .font(.headline)
                }

                HStack(spacing: 14) {
                    ForEach(0..<4, id: \.self) { index in
                        Circle()
                            .fill(
                                index < pin.count
                                    ? Color.accentColor
                                    : Color.secondary.opacity(0.25)
                            )
                            .frame(width: 14, height: 14)
                    }
                }
                .modifier(PINShakeEffect(animatableData: isIncorrect ? 1 : 0))

                LazyVGrid(
                    columns: Array(repeating: GridItem(.flexible()), count: 3),
                    spacing: 12
                ) {
                    ForEach(Array(numbers.enumerated()), id: \.offset) { _, value in
                        if value.isEmpty {
                            Color.clear.frame(height: 48)
                        } else {
                            Button {
                                tap(value)
                            } label: {
                                if value == "delete.left" {
                                    Image(systemName: value)
                                } else {
                                    Text(value).font(.title3.bold())
                                }
                            }
                            .frame(maxWidth: .infinity, minHeight: 48)
                            .buttonStyle(.bordered)
                        }
                    }
                }
                .frame(maxWidth: 320)

                if isIncorrect {
                    Text("PIN 不正確")
                        .foregroundStyle(.red)
                        .font(.callout.bold())
                }
            }
            .padding()
            .navigationTitle("確認經手員工")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("取消") { dismiss() }
                }
            }
            .onAppear {
                if selectedEmployee == nil {
                    selectedEmployeeID = employees.first?.id ?? ""
                }
            }
        }
    }

    private func tap(_ value: String) {
        isIncorrect = false

        if value == "delete.left" {
            if !pin.isEmpty {
                pin.removeLast()
            }
            return
        }

        guard selectedEmployee != nil,
              pin.count < 4 else { return }
        pin.append(value)
        guard pin.count == 4,
              let employee = selectedEmployee else { return }

        if PasswordHasher.verify(pin, against: employee.passwordHash) {
            onVerified(employee)
            dismiss()
        } else {
            withAnimation(.default) {
                isIncorrect = true
            }
            Task {
                try? await Task.sleep(for: .milliseconds(450))
                pin = ""
            }
        }
    }

    private func resetPIN() {
        pin = ""
        isIncorrect = false
    }
}

private struct PINShakeEffect: GeometryEffect {
    var amount: CGFloat = 8
    var shakesPerUnit = 3
    var animatableData: CGFloat

    func effectValue(size: CGSize) -> ProjectionTransform {
        ProjectionTransform(
            CGAffineTransform(
                translationX: amount * sin(animatableData * .pi * CGFloat(shakesPerUnit)),
                y: 0
            )
        )
    }
}
