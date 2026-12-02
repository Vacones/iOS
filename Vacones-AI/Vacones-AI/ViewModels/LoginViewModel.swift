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
    /// "Recordar sesión en este dispositivo". Si se desmarca, la sesión dura hasta cerrar la app.
    var rememberSession = UserDefaults.standard.object(forKey: LoginViewModel.rememberKey) as? Bool ?? true

    static let rememberKey = "rememberSession"

    private(set) var isLoading = false
    private(set) var errorMessage: String?
    private(set) var user: User?
    private(set) var isAuthenticated: Bool

    private let requirement: UserLoginRequirementProtocol
    private let profileRequirement: UserProfileRequirementProtocol
    private let ranchRequirement: RanchRequirementProtocol

    init(requirement: UserLoginRequirementProtocol = UserLoginRequirement.shared,
         profileRequirement: UserProfileRequirementProtocol = UserProfileRequirement.shared,
         ranchRequirement: RanchRequirementProtocol = RanchRequirement.shared) {
        self.requirement = requirement
        self.profileRequirement = profileRequirement
        self.ranchRequirement = ranchRequirement
        isAuthenticated = requirement.isLoggedIn
    }

    var canSubmit: Bool { !isLoading }

    /// Cuenta nueva: se muestra el onboarding antes de la lista de ranchos.
    var needsOnboarding: Bool { user?.isNewAccount == true }

    /// El onboarding es para quien va a ser dueño de su rancho. Si la cuenta nueva ya entró
    /// a ranchos de otra persona (invitación o código) y no es dueña de ninguno, se marca
    /// como terminado y entra directo a la app. Si no tiene ranchos, lo verá para crear el suyo.
    private func skipOnboardingIfNotOwner() async {
        guard needsOnboarding, let ranches = try? await ranchRequirement.getRanches() else { return }
        let ownsRanch = ranches.contains { $0.role == .owner }
        if !ranches.isEmpty && !ownsRanch {
            await finishOnboarding()
        }
    }

    /// Termina el onboarding en el backend. Si falla, igual deja entrar a la app;
    /// el onboarding volverá a aparecer la próxima vez que se abra.
    func finishOnboarding() async {
        do {
            user = try await profileRequirement.completeOnboarding()
        } catch APIError.unauthorized {
            logout()
        } catch {
            if let user {
                self.user = User(id: user.id, fullName: user.fullName, email: user.email,
                                 createdAt: user.createdAt, isNewAccount: false)
            }
        }
    }

    func login() async {
        errorMessage = nil
        guard !Validation.trimmed(email).isEmpty, !password.isEmpty else {
            errorMessage = "Escribe tu correo y tu contraseña."
            return
        }
        isLoading = true
        defer { isLoading = false }
        UserDefaults.standard.set(rememberSession, forKey: Self.rememberKey)
        do {
            user = try await requirement.login(email: email, password: password)
            password = ""
            await skipOnboardingIfNotOwner()
            isAuthenticated = true
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    /// Al abrir la app: si hay token guardado, comprueba que siga siendo válido.
    func restoreSession() async {
        guard requirement.isLoggedIn else { return }
        // Sin "Recordar sesión", la sesión anterior no se restaura al abrir la app.
        if UserDefaults.standard.object(forKey: Self.rememberKey) as? Bool == false, user == nil {
            logout()
            return
        }
        do {
            user = try await profileRequirement.getProfile()
            await skipOnboardingIfNotOwner()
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
