//
//  APIError.swift
//  Vacones-AI
//
//  Created by Ximena Perez Escalante on 23/11/26.
//

import Foundation

/// Errores que puede devolver la capa de red, ya traducidos a casos que la UI entiende.
enum APIError: LocalizedError, Equatable {
    case badRequest(String)        // 400: datos inválidos
    case unauthorized(String)      // 401: sin token, token inválido o credenciales incorrectas
    case forbidden(String)         // 403: el rol no permite la acción
    case notFound(String)          // 404: registro o rancho no encontrado
    case conflict(String)          // 409: duplicado o estado incorrecto (p. ej. análisis no completado)
    case server(status: Int, message: String)
    case invalidResponse
    case decoding(String)
    case transport(String)
    case validation(String)        // Validación local antes de llamar al backend

    var errorDescription: String? {
        switch self {
        case .badRequest(let message), .unauthorized(let message), .forbidden(let message),
             .notFound(let message), .conflict(let message), .validation(let message):
            return message
        case .server(_, let message):
            return message
        case .invalidResponse:
            return "Respuesta inválida del servidor"
        case .decoding:
            return "No se pudo leer la respuesta del servidor"
        case .transport:
            return "No se pudo conectar con el servidor"
        }
    }

    /// Construye el error a partir del código HTTP y el cuerpo `{ "error": "..." }` del backend.
    static func from(status: Int, data: Data) -> APIError {
        let message = (try? JSONDecoder().decode(ErrorBody.self, from: data))?.error
            ?? HTTPURLResponse.localizedString(forStatusCode: status)
        switch status {
        case 400: return .badRequest(message)
        case 401: return .unauthorized(message)
        case 403: return .forbidden(message)
        case 404: return .notFound(message)
        case 409: return .conflict(message)
        default: return .server(status: status, message: message)
        }
    }

    private struct ErrorBody: Decodable { let error: String }
}
