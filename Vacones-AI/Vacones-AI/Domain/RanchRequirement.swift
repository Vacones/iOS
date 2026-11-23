//
//  RanchRequirement.swift
//  Vacones-AI
//
//  Created by Ximena Perez Escalante on 23/11/26.
//

import Foundation

protocol RanchRequirementProtocol {
    func getRanches() async throws -> [Ranch]
    func createRanch(name: String, timezone: String) async throws -> Ranch
    func updateRanch(ranchId: String, name: String?, timezone: String?) async throws -> Ranch
    func getMembers(ranchId: String) async throws -> [RanchMember]
    func addMember(ranchId: String, email: String, role: RanchRole) async throws -> Membership
    func getDashboard(ranchId: String) async throws -> RanchDashboard
}

final class RanchRequirement: RanchRequirementProtocol {
    static let shared = RanchRequirement()

    private let repository: RanchRepository

    init(repository: RanchRepository = .shared) {
        self.repository = repository
    }

    func getRanches() async throws -> [Ranch] {
        try await repository.list()
    }

    func createRanch(name: String, timezone: String = TimeZone.current.identifier) async throws -> Ranch {
        let name = try Validation.requireText(name, field: "El nombre del rancho")
        return try await repository.create(CreateRanchRequest(name: name, timezone: timezone))
    }

    func updateRanch(ranchId: String, name: String?, timezone: String?) async throws -> Ranch {
        let body = UpdateRanchRequest(
            name: try name.map { try Validation.requireText($0, field: "El nombre del rancho") },
            timezone: timezone
        )
        guard body.name != nil || body.timezone != nil else { throw APIError.validation("No hay cambios") }
        return try await repository.update(ranchId: ranchId, body)
    }

    func getMembers(ranchId: String) async throws -> [RanchMember] {
        try await repository.members(ranchId: ranchId)
    }

    /// Solo el dueño puede agregar miembros; la cuenta debe existir.
    func addMember(ranchId: String, email: String, role: RanchRole) async throws -> Membership {
        guard role != .owner else { throw APIError.validation("Solo puede haber un dueño por rancho") }
        return try await repository.addMember(ranchId: ranchId, AddMemberRequest(email: try Validation.email(email), role: role))
    }

    func getDashboard(ranchId: String) async throws -> RanchDashboard {
        try await repository.dashboard(ranchId: ranchId)
    }
}
