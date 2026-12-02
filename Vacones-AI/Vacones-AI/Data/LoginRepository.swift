//
//  LoginRepository.swift
//  Vacones-AI
//
//  Created by Ximena Perez Escalante on 22/11/26.
//

import Foundation

/// Autenticación y perfil del usuario.
/// Endpoints: /health, /api/auth/register, /api/auth/login, /api/me, /api/me/password, /api/me/onboarding/complete
final class LoginRepository {
    static let shared = LoginRepository()

    private let service: NetworkAPIService
    private let tokenStore: TokenStore

    init(service: NetworkAPIService = .shared, tokenStore: TokenStore = .shared) {
        self.service = service
        self.tokenStore = tokenStore
    }

    var isLoggedIn: Bool { tokenStore.hasToken }

    // MARK: Salud

    /// GET /health
    func health() async throws -> HealthResponse {
        try await service.request(.get, "/health", authenticated: false)
    }

    // MARK: Autenticación

    /// POST /api/auth/register → 201. Guarda el token de la nueva cuenta.
    func register(_ body: RegisterRequest) async throws -> User {
        let response: AuthResponse = try await service.request(.post, "/api/auth/register", body: body, authenticated: false)
        tokenStore.token = response.token
        return response.user
    }

    /// POST /api/auth/login → 200. Guarda el token.
    func login(_ body: LoginRequest) async throws -> User {
        let response: AuthResponse = try await service.request(.post, "/api/auth/login", body: body, authenticated: false)
        tokenStore.token = response.token
        return response.user
    }

    func logout() {
        tokenStore.clear()
    }

    // MARK: Perfil

    /// GET /api/me
    func profile() async throws -> User {
        try await service.request(.get, "/api/me")
    }

    /// PATCH /api/me
    func updateProfile(_ body: UpdateProfileRequest) async throws -> User {
        try await service.request(.patch, "/api/me", body: body)
    }

    /// POST /api/me/password
    func changePassword(_ body: ChangePasswordRequest) async throws -> ChangePasswordResponse {
        try await service.request(.post, "/api/me/password", body: body)
    }

    /// POST /api/me/onboarding/complete → perfil con `is_new_account = false`.
    func completeOnboarding() async throws -> User {
        try await service.request(.post, "/api/me/onboarding/complete")
    }
}
