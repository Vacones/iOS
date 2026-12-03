//
//  SignUpViewModel.swift
//  Vacones-AI
//
//  Created by Ximena Perez Escalante on 22/11/26.
//

import Foundation
import Observation

@Observable
final class SignUpViewModel {
    var fullName = ""
    var email = ""
    var password = ""
    var confirmPassword = ""

    private(set) var isLoading = false
    private(set) var errorMessage: String?
    private(set) var user: User?

    private let requirement: UserSignUpRequirementProtocol

    init(requirement: UserSignUpRequirementProtocol = UserSignUpRequirement.shared) {
        self.requirement = requirement
    }

    var isRegistered: Bool { user != nil }

    var passwordHint: String? {
        guard !password.isEmpty, password.count < APIConfig.passwordMinLength else { return nil }
        return "Mínimo \(APIConfig.passwordMinLength) caracteres"
    }

    /// Casilla "Acepto el aviso de privacidad". Sin marcarla no se puede crear la cuenta.
    var acceptedPrivacy = false

    var canSubmit: Bool {
        !fullName.isEmpty && !email.isEmpty && !password.isEmpty && !confirmPassword.isEmpty
            && acceptedPrivacy && !isLoading
    }

    func signUp() async {
        isLoading = true
        errorMessage = nil
        defer { isLoading = false }
        do {
            user = try await requirement.signUp(fullName: fullName, email: email,
                                                password: password, confirmPassword: confirmPassword)
            password = ""
            confirmPassword = ""
        } catch APIError.conflict {
            errorMessage = "Ya existe una cuenta con ese correo"
        } catch {
            errorMessage = error.localizedDescription
        }
    }
}
