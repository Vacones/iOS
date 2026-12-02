//
//  CowRequirement.swift
//  Vacones-AI
//
//  Created by Ximena Perez Escalante on 23/11/26.
//

import Foundation

protocol CowRequirementProtocol {
    func getCows(ranchId: String, status: CowStatus?) async throws -> [Cow]
    func getCow(ranchId: String, cowId: String) async throws -> Cow
    func createCow(ranchId: String, earTag: String, name: String?, breed: String?, corralId: String?, notes: String?) async throws -> Cow
    func updateCow(ranchId: String, cowId: String, changes: UpdateCowRequest) async throws -> Cow
    func archiveCow(ranchId: String, cowId: String) async throws -> Cow
    func createCow(ranchId: String, form: CowForm) async throws -> Cow
    func updateCow(ranchId: String, cowId: String, form: CowForm) async throws -> Cow
}

final class CowRequirement: CowRequirementProtocol {
    static let shared = CowRequirement()

    private let repository: CowRepository

    init(repository: CowRepository = .shared) {
        self.repository = repository
    }

    func getCows(ranchId: String, status: CowStatus? = .active) async throws -> [Cow] {
        try await repository.list(ranchId: ranchId, status: status)
    }

    func getCow(ranchId: String, cowId: String) async throws -> Cow {
        try await repository.get(ranchId: ranchId, cowId: cowId)
    }

    /// 409 si el arete ya existe en el rancho.
    func createCow(ranchId: String, earTag: String, name: String? = nil, breed: String? = nil,
                   corralId: String? = nil, notes: String? = nil) async throws -> Cow {
        let body = CreateCowRequest(
            earTag: try Validation.requireText(earTag, field: "El arete", max: 100),
            name: try Validation.optionalText(name, field: "El nombre", max: 120),
            breed: try Validation.optionalText(breed, field: "La raza", max: 120),
            corralId: corralId,
            notes: try Validation.optionalText(notes, field: "Las notas")
        )
        return try await repository.create(ranchId: ranchId, body)
    }

    func updateCow(ranchId: String, cowId: String, changes: UpdateCowRequest) async throws -> Cow {
        var body = changes
        body.earTag = try changes.earTag.map { try Validation.requireText($0, field: "El arete", max: 100) }
        body.name = try Validation.optionalText(changes.name, field: "El nombre", max: 120)
        body.breed = try Validation.optionalText(changes.breed, field: "La raza", max: 120)
        body.notes = try Validation.optionalText(changes.notes, field: "Las notas")
        guard body.earTag != nil || body.name != nil || body.breed != nil || body.corralId != nil
                || body.notes != nil || body.status != nil else {
            throw APIError.validation("No hay cambios")
        }
        return try await repository.update(ranchId: ranchId, cowId: cowId, body)
    }

    func archiveCow(ranchId: String, cowId: String) async throws -> Cow {
        try await repository.update(ranchId: ranchId, cowId: cowId, UpdateCowRequest(status: .archived))
    }

    /// Registro con todos los datos del formulario de Android (fecha de nacimiento y peso incluidos).
    func createCow(ranchId: String, form: CowForm) async throws -> Cow {
        if let error = form.validationError { throw APIError.validation(error) }
        var body = form.createRequest
        body = CreateCowRequest(
            earTag: try Validation.requireText(body.earTag, field: "El arete", max: 100),
            name: try Validation.optionalText(body.name, field: "El nombre", max: 120),
            breed: body.breed, corralId: body.corralId,
            notes: try Validation.optionalText(body.notes, field: "Las notas"),
            birthDate: body.birthDate, weightKg: body.weightKg, weightMeasuredOn: body.weightMeasuredOn)
        return try await repository.create(ranchId: ranchId, body)
    }

    /// Guarda la ficha completa (PATCH con todos los campos del formulario).
    func updateCow(ranchId: String, cowId: String, form: CowForm) async throws -> Cow {
        if let error = form.validationError { throw APIError.validation(error) }
        var body = form.updateRequest
        body.earTag = try Validation.requireText(form.earTag, field: "El arete", max: 100)
        body.name = try Validation.optionalText(body.name, field: "El nombre", max: 120)
        body.notes = try Validation.optionalText(body.notes, field: "Las notas")
        return try await repository.update(ranchId: ranchId, cowId: cowId, body)
    }
}
