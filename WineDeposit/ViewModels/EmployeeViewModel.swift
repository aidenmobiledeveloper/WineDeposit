import Foundation
import SwiftData

@MainActor
final class EmployeeViewModel: ObservableObject {
    @Published var employeeID = ""
    @Published var name = ""
    @Published var pin = ""
    @Published var role: EmployeeRole = .staff

    var isValid: Bool {
        !employeeID.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
            && !name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
            && pin.count == 4
            && pin.allSatisfy(\.isNumber)
    }

    func save(context: ModelContext) throws {
        guard pin.count == 4, pin.allSatisfy(\.isNumber) else {
            throw ValidationError.invalidPIN
        }

        let normalizedID = employeeID
            .trimmingCharacters(in: .whitespacesAndNewlines)
            .uppercased()
        let descriptor = FetchDescriptor<Employee>(
            predicate: #Predicate { $0.id == normalizedID }
        )
        guard try context.fetchCount(descriptor) == 0 else {
            throw ValidationError.duplicateEmployeeID
        }

        context.insert(
            Employee(
                id: normalizedID,
                name: name.trimmingCharacters(in: .whitespacesAndNewlines),
                passwordHash: PasswordHasher.hash(pin),
                role: role
            )
        )
        try context.save()
    }
}
