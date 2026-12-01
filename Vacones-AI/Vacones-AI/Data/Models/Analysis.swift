//
//  Analysis.swift
//  Vacones-AI
//
//  Created by Ximena Perez Escalante on 23/11/26.
//

import Foundation

enum CaptureSource: String, Codable {
    case camera, gallery
}

/// Estados del análisis: created → uploaded → processing → completed | not_evaluable | failed
enum AnalysisStatus: String, Codable {
    case created, uploaded, processing, completed
    case notEvaluable = "not_evaluable"
    case failed
}

struct Analysis: Decodable, Identifiable, Equatable {
    let id: String
    let ranchId: String
    let cowId: String
    let requestedBy: String
    let clientRequestId: String
    let captureSource: CaptureSource
    let status: AnalysisStatus
    let imageS3Key: String?
    let imageS3Keys: [String]?
    /// BCS original del modelo (1.00 a 5.00).
    let predictedBcs: Double?
    let modelVersion: String?
    let abstentionReason: String?
    let errorCode: String?
    let createdAt: String?
    let completedAt: String?

    enum CodingKeys: String, CodingKey {
        case id, ranchId, cowId, requestedBy, clientRequestId, captureSource, status
        case imageS3Key, imageS3Keys, predictedBcs, modelVersion, abstentionReason, errorCode, createdAt, completedAt
    }

    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        id = try c.decode(String.self, forKey: .id)
        ranchId = try c.decode(String.self, forKey: .ranchId)
        cowId = try c.decode(String.self, forKey: .cowId)
        requestedBy = try c.decode(String.self, forKey: .requestedBy)
        clientRequestId = try c.decode(String.self, forKey: .clientRequestId)
        captureSource = try c.decode(CaptureSource.self, forKey: .captureSource)
        status = try c.decode(AnalysisStatus.self, forKey: .status)
        imageS3Key = try c.decodeIfPresent(String.self, forKey: .imageS3Key)
        imageS3Keys = try c.decodeIfPresent([String].self, forKey: .imageS3Keys)
        predictedBcs = try c.decodeFlexibleDoubleIfPresent(forKey: .predictedBcs)
        modelVersion = try c.decodeIfPresent(String.self, forKey: .modelVersion)
        abstentionReason = try c.decodeIfPresent(String.self, forKey: .abstentionReason)
        errorCode = try c.decodeIfPresent(String.self, forKey: .errorCode)
        createdAt = try c.decodeIfPresent(String.self, forKey: .createdAt)
        completedAt = try c.decodeIfPresent(String.self, forKey: .completedAt)
    }
}

struct CreateAnalysisRequest: Encodable {
    let captureSource: CaptureSource
    /// Permite reintentar sin duplicar el análisis.
    var clientRequestId: String? = nil
}

/// Respuesta de `POST /analyses/:analysisId/photos`.
struct PhotoUploadResponse: Decodable, Equatable {
    let analysisId: String
    let status: AnalysisStatus
    let photoKeys: [String]
}

/// Resultado crudo del microservicio BCS.
struct BCSPrediction: Decodable, Equatable {
    let analysisId: String
    /// nil si ninguna foto fue válida (análisis `not_evaluable`).
    let bcs: Double?
    /// Fotos que usó el modelo (`n_fotos_usadas`).
    let nFotosUsadas: Int?
    /// Fotos que descartó el modelo y por qué (`fotos_rechazadas`).
    let fotosRechazadas: [RejectedPhoto]?
    /// El modelo marca la vaca como posible flaca (`alerta_flaca`).
    let alertaFlaca: Bool?
    let error: String?

    struct RejectedPhoto: Decodable, Equatable {
        let foto: String?
        let motivo: String?
    }
}

/// Respuesta de `POST /analyses/:analysisId/predict`.
struct PredictionResponse: Decodable {
    let analysis: Analysis
    let prediction: BCSPrediction
}

struct ConfirmAnalysisRequest: Encodable {
    var notes: String?
}

/// BCS final guardado en la ficha de la vaca.
struct BCSAssessment: Decodable, Identifiable, Equatable {
    let id: String
    let ranchId: String
    let cowId: String
    let analysisId: String
    let reviewedBy: String
    let bcs: Double
    let notes: String?
    let assessedAt: String?
    let createdAt: String?

    enum CodingKeys: String, CodingKey {
        case id, ranchId, cowId, analysisId, reviewedBy, bcs, notes, assessedAt, createdAt
    }

    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        id = try c.decode(String.self, forKey: .id)
        ranchId = try c.decode(String.self, forKey: .ranchId)
        cowId = try c.decode(String.self, forKey: .cowId)
        analysisId = try c.decode(String.self, forKey: .analysisId)
        reviewedBy = try c.decode(String.self, forKey: .reviewedBy)
        bcs = try c.decodeFlexibleDouble(forKey: .bcs)
        notes = try c.decodeIfPresent(String.self, forKey: .notes)
        assessedAt = try c.decodeIfPresent(String.self, forKey: .assessedAt)
        createdAt = try c.decodeIfPresent(String.self, forKey: .createdAt)
    }
}
