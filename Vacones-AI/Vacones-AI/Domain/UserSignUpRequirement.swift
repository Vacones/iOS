//
//  UserSignUpRequirement.swift
//  Vacones-AI
//
//  Created by Ximena Perez Escalante on 22/11/26.
//

import Foundation

protocol UserSignUpRequirementProtocol {
    func signUp(fullName: String, email: String, password: String, confirmPassword: String) async throws -> User
}

final class UserSignUpRequirement: UserSignUpRequirementProtocol {
    static let shared = UserSignUpRequirement()

    private let repository: LoginRepository

    init(repository: LoginRepository = .shared) {
        self.repository = repository
    }

    /// Crea la cuenta y deja la sesión iniciada. 409 si el correo ya está registrado.
    func signUp(fullName: String, email: String, password: String, confirmPassword: String) async throws -> User {
        let name = try Validation.requireText(fullName, field: "El nombre")
        let email = try Validation.email(email)
        let password = try Validation.newPassword(password)
        guard password == confirmPassword else { throw APIError.validation("Las contraseñas no coinciden") }
        return try await repository.register(RegisterRequest(fullName: name, email: email, password: password))
    }
}
