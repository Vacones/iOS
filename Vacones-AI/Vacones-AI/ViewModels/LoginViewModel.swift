//
//  LoginViewModel.swift
//  Vacones-AI
//
//  Created by Ximena Perez Escalante on 22/11/26.
//

import Foundation
import Observation

@Observable
final class LoginViewModel {
    var email = ""
    var password = ""

    private(set) var isLoading = false
    private(set) var errorMessage: String?
    private(set) var user: User?
    private(set) var isAuthenticated: Bool

    private let requirement: UserLoginRequirementProtocol
    private let profileRequirement: UserProfileRequirementProtocol

    init(requirement: UserLoginRequirementProtocol = UserLoginRequirement.shared,
         profileRequirement: UserProfileRequirementProtocol = UserProfileRequirement.shared) {
        self.requirement = requirement
        self.profileRequirement = profileRequirement
        isAuthenticated = requirement.isLoggedIn
    }

    var canSubmit: Bool { !email.isEmpty && !password.isEmpty && !isLoading }

    func login() async {
        isLoading = true
        errorMessage = nil
        defer { isLoading = false }
        do {
            user = try await requirement.login(email: email, password: password)
            password = ""
            isAuthenticated = true
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    /// Al abrir la app: si hay token guardado, comprueba que siga siendo válido.
    func restoreSession() async {
        guard requirement.isLoggedIn else { return }
        do {
            user = try await profileRequirement.getProfile()
            isAuthenticated = true
        } catch APIError.unauthorized {
            logout()
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    func logout() {
        requirement.logout()
        user = nil
        isAuthenticated = false
    }
}
