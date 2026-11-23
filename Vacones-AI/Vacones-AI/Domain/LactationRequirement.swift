//
//  LactationRequirement.swift
//  Vacones-AI
//
//  Created by Ximena Perez Escalante on 23/11/26.
//

import Foundation

protocol LactationRequirementProtocol {
    func getLactations(ranchId: String, cowId: String) async throws -> [Lactation]
    func startLactation(ranchId: String, cowId: String, calvingDate: Date) async throws -> Lactation
    func endLactation(ranchId: String, cowId: String, lactationId: String, endedOn: Date) async throws -> Lactation
}

final class LactationRequirement: LactationRequirementProtocol {
    static let shared = LactationRequirement()

    private let repository: LactationRepository

    init(repository: LactationRepository = .shared) {
        self.repository = repository
    }

    func getLactations(ranchId: String, cowId: String) async throws -> [Lactation] {
        try await repository.list(ranchId: ranchId, cowId: cowId)
    }

    /// Solo puede haber una lactancia abierta por vaca (409 si ya hay una).
    func startLactation(ranchId: String, cowId: String, calvingDate: Date) async throws -> Lactation {
        try await repository.create(ranchId: ranchId, cowId: cowId, calvingDate: Validation.apiDate(calvingDate))
    }

    /// La fecha de fin no puede ser anterior al parto.
    func endLactation(ranchId: String, cowId: String, lactationId: String, endedOn: Date) async throws -> Lactation {
        try await repository.end(ranchId: ranchId, cowId: cowId, lactationId: lactationId, endedOn: Validation.apiDate(endedOn))
    }
}
