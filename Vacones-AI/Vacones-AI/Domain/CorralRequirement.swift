//
//  CorralRequirement.swift
//  Vacones-AI
//
//  Created by Ximena Perez Escalante on 23/11/26.
//

import Foundation

protocol CorralRequirementProtocol {
    func getCorrals(ranchId: String) async throws -> [Corral]
    func createCorral(ranchId: String, name: String) async throws -> Corral
    func renameCorral(ranchId: String, corralId: String, name: String) async throws -> Corral
}

final class CorralRequirement: CorralRequirementProtocol {
    static let shared = CorralRequirement()

    private let repository: CorralRepository

    init(repository: CorralRepository = .shared) {
        self.repository = repository
    }

    func getCorrals(ranchId: String) async throws -> [Corral] {
        try await repository.list(ranchId: ranchId)
    }

    func createCorral(ranchId: String, name: String) async throws -> Corral {
        try await repository.create(ranchId: ranchId, name: try Validation.requireText(name, field: "El nombre del corral"))
    }

    func renameCorral(ranchId: String, corralId: String, name: String) async throws -> Corral {
        try await repository.rename(ranchId: ranchId, corralId: corralId,
                                    name: try Validation.requireText(name, field: "El nombre del corral"))
    }
}
