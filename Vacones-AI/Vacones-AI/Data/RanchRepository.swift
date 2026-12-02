//
//  RanchRepository.swift
//  Vacones-AI
//
//  Created by Ximena Perez Escalante on 23/11/26.
//

import Foundation

/// Ranchos, miembros y tablero.
final class RanchRepository {
    static let shared = RanchRepository()

    private let service: NetworkAPIService

    init(service: NetworkAPIService = .shared) {
        self.service = service
    }

    /// GET /api/ranches
    func list() async throws -> [Ranch] {
        try await service.request(.get, "/api/ranches")
    }

    /// POST /api/ranches → 201. Quien lo crea queda como owner.
    func create(_ body: CreateRanchRequest) async throws -> Ranch {
        try await service.request(.post, "/api/ranches", body: body)
    }

    /// PATCH /api/ranches/:ranchId (solo owner)
    func update(ranchId: String, _ body: UpdateRanchRequest) async throws -> Ranch {
        try await service.request(.patch, "/api/ranches/\(ranchId)", body: body)
    }

    /// GET /api/ranches/:ranchId/members
    func members(ranchId: String) async throws -> [RanchMember] {
        try await service.request(.get, "/api/ranches/\(ranchId)/members")
    }

    /// POST /api/ranches/:ranchId/members → 201 (solo owner; 404 si el correo no está registrado)
    func addMember(ranchId: String, _ body: AddMemberRequest) async throws -> Membership {
        try await service.request(.post, "/api/ranches/\(ranchId)/members", body: body)
    }

    /// GET /api/ranches/:ranchId/dashboard
    func dashboard(ranchId: String) async throws -> RanchDashboard {
        try await service.request(.get, "/api/ranches/\(ranchId)/dashboard")
    }
}
