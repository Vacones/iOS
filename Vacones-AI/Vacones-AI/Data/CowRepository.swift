//
//  CowRepository.swift
//  Vacones-AI
//
//  Created by Ximena Perez Escalante on 23/11/26.
//

import Foundation

final class CowRepository {
    static let shared = CowRepository()

    private let service: NetworkAPIService

    init(service: NetworkAPIService = .shared) {
        self.service = service
    }

    /// GET /api/ranches/:ranchId/cows?status=active|archived
    func list(ranchId: String, status: CowStatus? = nil) async throws -> [Cow] {
        let query = status.map { [URLQueryItem(name: "status", value: $0.rawValue)] } ?? []
        return try await service.request(.get, "/api/ranches/\(ranchId)/cows", query: query)
    }

    /// GET /api/ranches/:ranchId/cows/:cowId
    func get(ranchId: String, cowId: String) async throws -> Cow {
        try await service.request(.get, "/api/ranches/\(ranchId)/cows/\(cowId)")
    }

    /// GET /api/ranches/:ranchId/cows/:cowId/photo → JPEG de la primera foto del último análisis.
    /// Devuelve `nil` si la vaca todavía no tiene fotos (404).
    func photo(ranchId: String, cowId: String) async throws -> Data? {
        do {
            return try await service.data("/api/ranches/\(ranchId)/cows/\(cowId)/photo", accept: "image/jpeg")
        } catch APIError.notFound {
            return nil
        }
    }

    /// POST /api/ranches/:ranchId/cows → 201 (409 si el arete ya existe en el rancho)
    func create(ranchId: String, _ body: CreateCowRequest) async throws -> Cow {
        try await service.request(.post, "/api/ranches/\(ranchId)/cows", body: body)
    }

    /// PATCH /api/ranches/:ranchId/cows/:cowId
    func update(ranchId: String, cowId: String, _ body: UpdateCowRequest) async throws -> Cow {
        try await service.request(.patch, "/api/ranches/\(ranchId)/cows/\(cowId)", body: body)
    }
}
