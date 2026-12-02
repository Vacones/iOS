//
//  UserProfileRequirement.swift
//  Vacones-AI
//
//  Created by Ximena Perez Escalante on 22/11/26.
//

import Foundation

protocol UserProfileRequirementProtocol {
    func getProfile() async throws -> User
    func updateProfile(fullName: String?, email: String?) async throws -> User
    func changePassword(current: String, new: String) async throws
    func completeOnboarding() async throws -> User
}

final class UserProfileRequirement: UserProfileRequirementProtocol {
    static let shared = UserProfileRequirement()

    private let repository: LoginRepository

    init(repository: LoginRepository = .shared) {
        self.repository = repository
    }

    func getProfile() async throws -> User {
        try await repository.profile()
    }

    /// Envía solo los campos que cambian.
    func updateProfile(fullName: String?, email: String?) async throws -> User {
        let body = UpdateProfileRequest(
            fullName: try fullName.map { try Validation.requireText($0, field: "El nombre") },
            email: try email.map { try Validation.email($0) }
        )
        guard body.fullName != nil || body.email != nil else { throw APIError.validation("No hay cambios") }
        return try await repository.updateProfile(body)
    }

    /// 401 si la contraseña actual es incorrecta.
    func changePassword(current: String, new: String) async throws {
        guard !current.isEmpty else { throw APIError.validation("Escribe tu contraseña actual") }
        let newPassword = try Validation.newPassword(new)
        _ = try await repository.changePassword(ChangePasswordRequest(currentPassword: current, newPassword: newPassword))
    }

    /// Marca el onboarding como terminado para que no vuelva a aparecer.
    func completeOnboarding() async throws -> User {
        try await repository.completeOnboarding()
    }
}
