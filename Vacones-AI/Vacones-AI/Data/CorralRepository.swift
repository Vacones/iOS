//
//  CorralRepository.swift
//  Vacones-AI
//
//  Created by Ximena Perez Escalante on 23/11/26.
//

import Foundation

final class CorralRepository {
    static let shared = CorralRepository()

    private let service: NetworkAPIService

    init(service: NetworkAPIService = .shared) {
        self.service = service
    }

    /// GET /api/ranches/:ranchId/corrals
    func list(ranchId: String) async throws -> [Corral] {
        try await service.request(.get, "/api/ranches/\(ranchId)/corrals")
    }

    /// POST /api/ranches/:ranchId/corrals → 201 (409 si el nombre ya existe)
    func create(ranchId: String, name: String) async throws -> Corral {
        try await service.request(.post, "/api/ranches/\(ranchId)/corrals", body: CorralRequest(name: name))
    }

    /// PATCH /api/ranches/:ranchId/corrals/:corralId
    func rename(ranchId: String, corralId: String, name: String) async throws -> Corral {
        try await service.request(.patch, "/api/ranches/\(ranchId)/corrals/\(corralId)", body: CorralRequest(name: name))
    }
}
