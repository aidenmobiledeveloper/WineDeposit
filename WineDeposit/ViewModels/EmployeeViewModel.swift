import Foundation
import SwiftData

@MainActor
final class EmployeeViewModel: ObservableObject {
    @Published var employeeID = ""
    @Published var name = ""
    @Published var pin = ""
    @Published var role: EmployeeRole = .staff
    @Published var signatureData: Data?

    private let employee: Employee?

    init(employee: Employee? = nil) {
        self.employee = employee
        employeeID = employee?.id ?? ""
        name = employee?.name ?? ""
        role = employee?.role ?? .staff
        signatureData = employee?.signatureData
    }

    var isValid: Bool {
        !employeeID.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
            && !name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
            && isPINValid
            && signatureData != nil
    }

    var isEditing: Bool {
        employee != nil
    }

    func save(context: ModelContext) throws {
        guard isPINValid else {
            throw ValidationError.invalidPIN
        }

        let normalizedID = employeeID
            .trimmingCharacters(in: .whitespacesAndNewlines)
            .uppercased()
        let descriptor = FetchDescriptor<Employee>(
            predicate: #Predicate { $0.id == normalizedID }
        )
        let matchingEmployees = try context.fetch(descriptor)
        guard !matchingEmployees.contains(where: { $0 !== employee }) else {
            throw ValidationError.duplicateEmployeeID
        }

        if let employee {
            employee.id = normalizedID
            employee.name = name.trimmingCharacters(in: .whitespacesAndNewlines)
            if !pin.isEmpty {
                employee.passwordHash = PasswordHasher.hash(pin)
            }
            employee.signatureData = signatureData
            employee.role = role
        } else {
            context.insert(
                Employee(
                    id: normalizedID,
                    name: name.trimmingCharacters(in: .whitespacesAndNewlines),
                    passwordHash: PasswordHasher.hash(pin),
                    signatureData: signatureData,
                    role: role
                )
            )
        }
        try context.save()
    }

    private var isPINValid: Bool {
        if isEditing && pin.isEmpty {
            return true
        }
        return pin.count == 4 && pin.allSatisfy(\.isNumber)
    }
}
