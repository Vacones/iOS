//
//  UserLoginRequirement.swift
//  Vacones-AI
//
//  Created by Ximena Perez Escalante on 22/11/26.
//

import Foundation

protocol UserLoginRequirementProtocol {
    var isLoggedIn: Bool { get }
    func login(email: String, password: String) async throws -> User
    func logout()
    func checkServer() async throws -> HealthResponse
}

final class UserLoginRequirement: UserLoginRequirementProtocol {
    static let shared = UserLoginRequirement()

    private let repository: LoginRepository

    init(repository: LoginRepository = .shared) {
        self.repository = repository
    }

    var isLoggedIn: Bool { repository.isLoggedIn }

    func login(email: String, password: String) async throws -> User {
        let email = try Validation.email(email)
        guard !password.isEmpty else { throw APIError.validation("Escribe tu contraseña") }
        return try await repository.login(LoginRequest(email: email, password: password))
    }

    func logout() {
        repository.logout()
    }

    /// Verifica que el backend y la base de datos respondan.
    func checkServer() async throws -> HealthResponse {
        try await repository.health()
    }
}
