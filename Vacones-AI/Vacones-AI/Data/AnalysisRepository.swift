//
//  AnalysisRepository.swift
//  Vacones-AI
//
//  Created by Ximena Perez Escalante on 23/11/26.
//

import Foundation

/// Análisis BCS: creación, fotos, predicción, confirmación e historial.
final class AnalysisRepository {
    static let shared = AnalysisRepository()

    private let service: NetworkAPIService

    init(service: NetworkAPIService = .shared) {
        self.service = service
    }

    /// GET /api/ranches/:ranchId/cows/:cowId/analyses
    func list(ranchId: String, cowId: String) async throws -> [Analysis] {
        try await service.request(.get, "/api/ranches/\(ranchId)/cows/\(cowId)/analyses")
    }

    /// POST /api/ranches/:ranchId/cows/:cowId/analyses → 201, status "created"
    func create(ranchId: String, cowId: String, _ body: CreateAnalysisRequest) async throws -> Analysis {
        try await service.request(.post, "/api/ranches/\(ranchId)/cows/\(cowId)/analyses", body: body)
    }

    /// GET /api/ranches/:ranchId/analyses/:analysisId
    func get(ranchId: String, analysisId: String) async throws -> Analysis {
        try await service.request(.get, "/api/ranches/\(ranchId)/analyses/\(analysisId)")
    }

    /// POST /api/ranches/:ranchId/analyses/:analysisId/photos (multipart, campo "photos", 3 JPEG) → status "uploaded"
    func uploadPhotos(ranchId: String, analysisId: String, jpegs: [Data]) async throws -> PhotoUploadResponse {
        var form = MultipartFormData()
        for (index, data) in jpegs.enumerated() {
            form.addFile(field: "photos", fileName: "\(index + 1).jpg", mimeType: "image/jpeg", data: data)
        }
        return try await service.upload("/api/ranches/\(ranchId)/analyses/\(analysisId)/photos", form: form)
    }

    /// POST /api/ranches/:ranchId/analyses/:analysisId/predict → { analysis, prediction }
    /// El modelo puede tardar varios minutos, así que se amplía el timeout.
    func predict(ranchId: String, analysisId: String) async throws -> PredictionResponse {
        try await service.request(.post, "/api/ranches/\(ranchId)/analyses/\(analysisId)/predict", timeout: 300)
    }

    /// POST /api/ranches/:ranchId/analyses/:analysisId/confirm → 201 (409 si no está completado)
    func confirm(ranchId: String, analysisId: String, notes: String?) async throws -> BCSAssessment {
        try await service.request(.post, "/api/ranches/\(ranchId)/analyses/\(analysisId)/confirm",
                                  body: ConfirmAnalysisRequest(notes: notes))
    }

    /// GET /api/ranches/:ranchId/cows/:cowId/assessments
    func assessments(ranchId: String, cowId: String) async throws -> [BCSAssessment] {
        try await service.request(.get, "/api/ranches/\(ranchId)/cows/\(cowId)/assessments")
    }
}
