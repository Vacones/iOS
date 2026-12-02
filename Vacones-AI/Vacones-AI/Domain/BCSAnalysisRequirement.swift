//
//  BCSAnalysisRequirement.swift
//  Vacones-AI
//
//  Created by Ximena Perez Escalante on 23/11/26.
//

import Foundation
import UIKit

protocol BCSAnalysisRequirementProtocol {
    func startAnalysis(ranchId: String, cowId: String, source: CaptureSource) async throws -> Analysis
    func getAnalysis(ranchId: String, analysisId: String) async throws -> Analysis
    func uploadPhotos(ranchId: String, analysisId: String, jpegs: [Data]) async throws -> PhotoUploadResponse
    func predict(ranchId: String, analysisId: String) async throws -> PredictionResponse
    func confirm(ranchId: String, analysisId: String, notes: String?) async throws -> BCSAssessment
    func runAnalysis(ranchId: String, cowId: String, source: CaptureSource, jpegs: [Data]) async throws -> PredictionResponse
    func getAnalyses(ranchId: String, cowId: String) async throws -> [Analysis]
    func getAssessments(ranchId: String, cowId: String) async throws -> [BCSAssessment]
}

/// Flujo de un análisis BCS:
/// 1. `startAnalysis` → status "created"
/// 2. `uploadPhotos` (exactamente 3 JPEG, máx. 15 MB c/u) → "uploaded"
/// 3. `predict` → "completed" (con BCS), "not_evaluable" o "failed"
/// 4. `confirm` guarda el BCS en la ficha (409 si el análisis no está "completed")
final class BCSAnalysisRequirement: BCSAnalysisRequirementProtocol {
    static let shared = BCSAnalysisRequirement()

    private let repository: AnalysisRepository

    init(repository: AnalysisRepository = .shared) {
        self.repository = repository
    }

    func startAnalysis(ranchId: String, cowId: String, source: CaptureSource) async throws -> Analysis {
        try await repository.create(ranchId: ranchId, cowId: cowId,
                                    CreateAnalysisRequest(captureSource: source, clientRequestId: UUID().uuidString.lowercased()))
    }

    func getAnalysis(ranchId: String, analysisId: String) async throws -> Analysis {
        try await repository.get(ranchId: ranchId, analysisId: analysisId)
    }

    func uploadPhotos(ranchId: String, analysisId: String, jpegs: [Data]) async throws -> PhotoUploadResponse {
        try Self.validatePhotos(jpegs)
        return try await repository.uploadPhotos(ranchId: ranchId, analysisId: analysisId, jpegs: jpegs)
    }

    func predict(ranchId: String, analysisId: String) async throws -> PredictionResponse {
        try await repository.predict(ranchId: ranchId, analysisId: analysisId)
    }

    func confirm(ranchId: String, analysisId: String, notes: String?) async throws -> BCSAssessment {
        try await repository.confirm(ranchId: ranchId, analysisId: analysisId,
                                     notes: try Validation.optionalText(notes, field: "Las notas"))
    }

    /// Ejecuta los pasos 1 a 3 seguidos. Valida las fotos antes de crear el análisis.
    func runAnalysis(ranchId: String, cowId: String, source: CaptureSource, jpegs: [Data]) async throws -> PredictionResponse {
        try Self.validatePhotos(jpegs)
        let analysis = try await startAnalysis(ranchId: ranchId, cowId: cowId, source: source)
        _ = try await repository.uploadPhotos(ranchId: ranchId, analysisId: analysis.id, jpegs: jpegs)
        return try await predict(ranchId: ranchId, analysisId: analysis.id)
    }

    func getAnalyses(ranchId: String, cowId: String) async throws -> [Analysis] {
        try await repository.list(ranchId: ranchId, cowId: cowId)
    }

    func getAssessments(ranchId: String, cowId: String) async throws -> [BCSAssessment] {
        try await repository.assessments(ranchId: ranchId, cowId: cowId)
    }

    // MARK: Fotos

    /// Mismas reglas que el backend: 3 fotos, JPEG real (FF D8 FF), máx. 15 MB cada una.
    static func validatePhotos(_ jpegs: [Data]) throws {
        guard jpegs.count == APIConfig.photosPerAnalysis else {
            throw APIError.validation("Toma exactamente \(APIConfig.photosPerAnalysis) fotos")
        }
        for data in jpegs {
            guard data.count >= 3, data.prefix(3).elementsEqual([0xFF, 0xD8, 0xFF]) else {
                throw APIError.validation("Solo se aceptan fotos JPEG")
            }
            guard data.count <= APIConfig.maxPhotoBytes else {
                throw APIError.validation("Cada foto debe pesar máximo 15 MB")
            }
        }
    }

    /// Convierte una imagen de la cámara o galería a JPEG bajo el límite de 15 MB.
    static func jpegData(from image: UIImage) throws -> Data {
        for quality in stride(from: 0.9, through: 0.3, by: -0.15) {
            if let data = image.jpegData(compressionQuality: quality), data.count <= APIConfig.maxPhotoBytes {
                return data
            }
        }
        throw APIError.validation("La foto es demasiado grande")
    }
}
