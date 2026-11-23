//
//  LactationRepository.swift
//  Vacones-AI
//
//  Created by Ximena Perez Escalante on 23/11/26.
//

import Foundation

final class LactationRepository {
    static let shared = LactationRepository()

    private let service: NetworkAPIService

    init(service: NetworkAPIService = .shared) {
        self.service = service
    }

    private func path(_ ranchId: String, _ cowId: String) -> String {
        "/api/ranches/\(ranchId)/cows/\(cowId)/lactations"
    }

    /// GET .../cows/:cowId/lactations
    func list(ranchId: String, cowId: String) async throws -> [Lactation] {
        try await service.request(.get, path(ranchId, cowId))
    }

    /// POST .../cows/:cowId/lactations → 201 (409 si ya hay una abierta)
    func create(ranchId: String, cowId: String, calvingDate: String) async throws -> Lactation {
        try await service.request(.post, path(ranchId, cowId), body: CreateLactationRequest(calvingDate: calvingDate))
    }

    /// PATCH .../lactations/:lactationId/end
    func end(ranchId: String, cowId: String, lactationId: String, endedOn: String) async throws -> Lactation {
        try await service.request(.patch, "\(path(ranchId, cowId))/\(lactationId)/end", body: EndLactationRequest(endedOn: endedOn))
    }
}
