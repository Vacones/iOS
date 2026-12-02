//
//  ProfileViewModel.swift
//  Vacones-AI
//
//  Created by Ximena Perez Escalante on 23/11/26.
//

import Foundation
import Observation

@Observable
final class ProfileViewModel {
    let ranch: Ranch

    private(set) var user: User?
    /// Métricas del rancho para la pantalla de perfil (solo si se llama a `loadMetrics`).
    private(set) var dashboard: RanchDashboard?
    private(set) var isLoading = false
    private(set) var isSaving = false
    private(set) var errorMessage: String?
    private(set) var successMessage: String?

    // Editar perfil
    var draftName = ""
    var draftEmail = ""

    // Cambiar contraseña
    var currentPassword = ""
    var newPassword = ""
    var confirmPassword = ""

    private let profileRequirement: UserProfileRequirementProtocol
    private let loginRequirement: UserLoginRequirementProtocol
    private let ranchRequirement: RanchRequirementProtocol

    init(ranch: Ranch,
         profileRequirement: UserProfileRequirementProtocol = UserProfileRequirement.shared,
         loginRequirement: UserLoginRequirementProtocol = UserLoginRequirement.shared,
         ranchRequirement: RanchRequirementProtocol = RanchRequirement.shared) {
        self.ranch = ranch
        self.profileRequirement = profileRequirement
        self.loginRequirement = loginRequirement
        self.ranchRequirement = ranchRequirement
    }

    var passwordHint: String? {
        if !newPassword.isEmpty, newPassword.count < APIConfig.passwordMinLength {
            return "Mínimo \(APIConfig.passwordMinLength) caracteres"
        }
        if !confirmPassword.isEmpty, confirmPassword != newPassword {
            return "Las contraseñas no coinciden"
        }
        return nil
    }

    var canSaveProfile: Bool {
        guard let user, !isSaving else { return false }
        return Validation.trimmed(draftName) != user.fullName || Validation.trimmed(draftEmail).lowercased() != user.email
    }

    var canChangePassword: Bool {
        !currentPassword.isEmpty && !newPassword.isEmpty && newPassword == confirmPassword && !isSaving
    }

    func load() async {
        isLoading = user == nil
        errorMessage = nil
        defer { isLoading = false }
        do {
            user = try await profileRequirement.getProfile()
        } catch {
            errorMessage = error.userMessage
        }
    }

    /// Vacas activas y análisis completados del rancho. Si falla, las métricas muestran "—".
    func loadMetrics() async {
        if let dashboard = try? await ranchRequirement.getDashboard(ranchId: ranch.id) {
            self.dashboard = dashboard
        }
    }

    func startEditing() {
        draftName = user?.fullName ?? ""
        draftEmail = user?.email ?? ""
        errorMessage = nil
    }

    func saveProfile() async -> Bool {
        guard let user else { return false }
        isSaving = true
        errorMessage = nil
        defer { isSaving = false }
        let name = Validation.trimmed(draftName)
        let email = Validation.trimmed(draftEmail).lowercased()
        do {
            self.user = try await profileRequirement.updateProfile(
                fullName: name == user.fullName ? nil : name,
                email: email == user.email ? nil : email)
            successMessage = "Perfil actualizado"
            return true
        } catch APIError.conflict {
            errorMessage = "Ya existe una cuenta con ese correo"
            return false
        } catch {
            errorMessage = error.userMessage
            return false
        }
    }

    func changePassword() async -> Bool {
        isSaving = true
        errorMessage = nil
        defer { isSaving = false }
        do {
            try await profileRequirement.changePassword(current: currentPassword, new: newPassword)
            currentPassword = ""; newPassword = ""; confirmPassword = ""
            successMessage = "Contraseña actualizada"
            return true
        } catch APIError.unauthorized {
            errorMessage = "La contraseña actual no es correcta"
            return false
        } catch {
            errorMessage = error.userMessage
            return false
        }
    }

    func logout() {
        loginRequirement.logout()
        user = nil
    }
}
