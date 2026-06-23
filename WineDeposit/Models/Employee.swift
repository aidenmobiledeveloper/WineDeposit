import Foundation
import SwiftData

enum EmployeeRole: String, CaseIterable, Codable, Identifiable {
    case staff
    case manager

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .staff: "一般員工"
        case .manager: "店長"
        }
    }
}

@Model
final class Employee {
    var id: String = ""
    var name: String = ""
    var passwordHash: String = ""
    var roleRawValue: String = EmployeeRole.staff.rawValue
    var signatureData: Data?
    var createdAt: Date = Date()

    @Relationship(deleteRule: .nullify, inverse: \WineRecord.handler)
    var records: [WineRecord]? = []

    init(
        id: String,
        name: String,
        passwordHash: String,
        signatureData: Data? = nil,
        role: EmployeeRole = .staff
    ) {
        self.id = id
        self.name = name
        self.passwordHash = passwordHash
        self.signatureData = signatureData
        self.roleRawValue = role.rawValue
    }

    var role: EmployeeRole {
        get { EmployeeRole(rawValue: roleRawValue) ?? .staff }
        set { roleRawValue = newValue.rawValue }
    }

    var isManager: Bool {
        role == .manager
    }
}
