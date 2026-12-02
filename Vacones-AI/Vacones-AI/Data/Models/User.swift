//
//  User.swift
//  Vacones-AI
//
//  Created by Ximena Perez Escalante on 23/11/26.
//

import Foundation

struct User: Codable, Identifiable, Equatable {
    let id: String
    let fullName: String
    let email: String
    let createdAt: String?
    /// `true` mientras la cuenta no termine el onboarding. Puede faltar en backends anteriores a la migración 004.
    let isNewAccount: Bool?
}

struct AuthResponse: Decodable {
    let user: User
    let token: String
}

struct LoginRequest: Encodable {
    let email: String
    let password: String
}

struct RegisterRequest: Encodable {
    let fullName: String
    let email: String
    let password: String
}

struct UpdateProfileRequest: Encodable {
    var fullName: String?
    var email: String?
}

struct ChangePasswordRequest: Encodable {
    let currentPassword: String
    let newPassword: String
}

struct ChangePasswordResponse: Decodable {
    let changed: Bool
}

struct HealthResponse: Decodable {
    let status: String
    let database: String
}
