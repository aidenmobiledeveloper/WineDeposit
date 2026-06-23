import Foundation
import LocalAuthentication

enum AuthorizationError: LocalizedError {
    case biometricUnavailable
    case failed

    var errorDescription: String? {
        switch self {
        case .biometricUnavailable: "此裝置無法使用 Face ID／Touch ID，請改用主密碼。"
        case .failed: "身分驗證失敗。"
        }
    }
}

@MainActor
struct ManagerAuthorizationService {
    func authenticate(reason: String) async throws {
        let context = LAContext()
        context.localizedCancelTitle = "取消"
        context.localizedFallbackTitle = "使用主密碼"

        var error: NSError?
        guard context.canEvaluatePolicy(.deviceOwnerAuthenticationWithBiometrics, error: &error) else {
            throw AuthorizationError.biometricUnavailable
        }

        do {
            let success = try await context.evaluatePolicy(
                .deviceOwnerAuthenticationWithBiometrics,
                localizedReason: reason
            )
            guard success else { throw AuthorizationError.failed }
        } catch {
            throw AuthorizationError.failed
        }
    }
}
