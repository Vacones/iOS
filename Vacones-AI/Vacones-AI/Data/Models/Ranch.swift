//
//  Ranch.swift
//  Vacones-AI
//
//  Created by Ximena Perez Escalante on 23/11/26.
//

import Foundation

enum RanchRole: String, Codable, CaseIterable {
    case owner, manager, worker, viewer
}

struct Ranch: Codable, Identifiable, Equatable, Hashable {
    let id: String
    let name: String
    let timezone: String
    let createdAt: String?
    /// Solo viene en `GET /api/ranches` (tu rol en ese rancho).
    let role: RanchRole?
}

struct CreateRanchRequest: Encodable {
    let name: String
    var timezone: String? = nil
}

struct UpdateRanchRequest: Encodable {
    var name: String?
    var timezone: String?
}

/// Elemento de `GET /api/ranches/:ranchId/members`.
struct RanchMember: Codable, Identifiable, Equatable {
    let id: String
    let fullName: String
    let email: String
    let role: RanchRole
    let status: String
    let joinedAt: String?
}

struct AddMemberRequest: Encodable {
    let email: String
    /// El backend acepta manager, worker o viewer.
    let role: RanchRole
}

/// Respuesta de `POST /api/ranches/:ranchId/members`.
struct Membership: Decodable, Equatable {
    let ranchId: String
    let userId: String
    let role: RanchRole
    let status: String
    let joinedAt: String?
}

struct RanchDashboard: Decodable, Equatable {
    let activeCows: Int
    let corrals: Int
    let completedAnalyses: Int
    /// Promedio de BCS guardados; nil si aún no hay evaluaciones.
    let averageSavedBcs: Double?
    /// Evaluaciones con BCS ≤ 2.75.
    let lowBcsAssessments: Int

    enum CodingKeys: String, CodingKey {
        case activeCows, corrals, completedAnalyses, averageSavedBcs, lowBcsAssessments
    }

    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        activeCows = try c.decode(Int.self, forKey: .activeCows)
        corrals = try c.decode(Int.self, forKey: .corrals)
        completedAnalyses = try c.decode(Int.self, forKey: .completedAnalyses)
        averageSavedBcs = try c.decodeFlexibleDoubleIfPresent(forKey: .averageSavedBcs)
        lowBcsAssessments = try c.decode(Int.self, forKey: .lowBcsAssessments)
    }
}
