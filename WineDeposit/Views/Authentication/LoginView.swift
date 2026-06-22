import SwiftData
import SwiftUI

struct LoginView: View {
    @Query(sort: \Employee.name) private var employees: [Employee]
    @State private var selectedEmployee: Employee?

    var body: some View {
        NavigationStack {
            ScrollView {
                LazyVGrid(
                    columns: [GridItem(.adaptive(minimum: 150), spacing: 20)],
                    spacing: 20
                ) {
                    ForEach(employees) { employee in
                        Button {
                            selectedEmployee = employee
                        } label: {
                            VStack(spacing: 12) {
                                EmployeeAvatar(employee: employee, size: 72)
                                Text(employee.name)
                                    .font(.headline)
                                Text(employee.id)
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                            }
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 24)
                            .background(.thinMaterial, in: RoundedRectangle(cornerRadius: 18))
                        }
                        .buttonStyle(.plain)
                    }
                }
                .padding()
            }
            .navigationTitle("選擇員工")
            .sheet(item: $selectedEmployee) { employee in
                PINEntryView(employee: employee)
                    .presentationDetents([.medium])
            }
        }
    }
}

struct PINEntryView: View {
    @Environment(\.dismiss) private var dismiss
    @EnvironmentObject private var session: SessionStore

    let employee: Employee
    @State private var pin = ""
    @State private var isIncorrect = false

    private let numbers: [String] = ["1", "2", "3", "4", "5", "6", "7", "8", "9", "", "0", "delete.left"]

    var body: some View {
        VStack(spacing: 22) {
            EmployeeAvatar(employee: employee, size: 58)
            Text(employee.name).font(.title3.bold())

            HStack(spacing: 14) {
                ForEach(0..<4, id: \.self) { index in
                    Circle()
                        .fill(index < pin.count ? Color.accentColor : Color.secondary.opacity(0.25))
                        .frame(width: 14, height: 14)
                }
            }
            .modifier(ShakeEffect(animatableData: isIncorrect ? 1 : 0))

            LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 3), spacing: 12) {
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
    }

    private func tap(_ value: String) {
        isIncorrect = false
        if value == "delete.left" {
            if !pin.isEmpty { pin.removeLast() }
            return
        }

        guard pin.count < 4 else { return }
        pin.append(value)
        guard pin.count == 4 else { return }

        if session.login(employee: employee, pin: pin) {
            dismiss()
        } else {
            withAnimation(.default) { isIncorrect = true }
            Task {
                try? await Task.sleep(for: .milliseconds(450))
                pin = ""
            }
        }
    }
}

private struct ShakeEffect: GeometryEffect {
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
