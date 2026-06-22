import Foundation

@MainActor
final class SessionStore: ObservableObject {
    @Published private(set) var currentEmployee: Employee?

    var isAuthenticated: Bool {
        currentEmployee != nil
    }

    func login(employee: Employee, pin: String) -> Bool {
        guard PasswordHasher.verify(pin, against: employee.passwordHash) else {
            return false
        }
        currentEmployee = employee
        return true
    }

    func logout() {
        currentEmployee = nil
    }
}
