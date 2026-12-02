//
//  InvitationRepository.swift
//  Vacones-AI
//
//  Created by Ximena Perez Escalante on 01/12/26.
//

import Foundation

/// Invitación que recibió el usuario (`GET /api/me/invitations`).
struct Invitation: Decodable, Identifiable, Equatable {
    let id: String
    let ranchId: String
    let ranchName: String
    let role: String
    let invitedByName: String
}

/// Invitación enviada desde un rancho que sigue pendiente (`GET /api/ranches/:id/invitations`).
struct SentInvitation: Decodable, Identifiable, Equatable {
    let id: String
    let fullName: String
    let email: String
    let role: String
}

struct InvitationAnswer: Decodable {
    let id: String
    let ranchId: String
    let status: String
}

struct CreateInvitationRequest: Encodable {
    let email: String
    let role: String
}

/// Invitaciones para unirse a un rancho (mismos endpoints que la app de Android).
final class InvitationRepository {
    static let shared = InvitationRepository()

    private let service: NetworkAPIService

    init(service: NetworkAPIService = .shared) {
        self.service = service
    }

    /// GET /api/me/invitations
    func inbox() async throws -> [Invitation] {
        try await service.request(.get, "/api/me/invitations")
    }

    /// POST /api/me/invitations/:id/accept
    func accept(id: String) async throws -> InvitationAnswer {
        try await service.request(.post, "/api/me/invitations/\(id)/accept")
    }

    /// POST /api/me/invitations/:id/decline
    func decline(id: String) async throws -> InvitationAnswer {
        try await service.request(.post, "/api/me/invitations/\(id)/decline")
    }

    /// GET /api/ranches/:ranchId/invitations
    func sent(ranchId: String) async throws -> [SentInvitation] {
        try await service.request(.get, "/api/ranches/\(ranchId)/invitations")
    }

    /// POST /api/ranches/:ranchId/invitations
    func send(ranchId: String, email: String, role: RanchRole) async throws {
        let email = try Validation.email(email)
        let _: InvitationAnswer = try await service.request(.post, "/api/ranches/\(ranchId)/invitations",
                                                            body: CreateInvitationRequest(email: email, role: role.rawValue))
    }
}
