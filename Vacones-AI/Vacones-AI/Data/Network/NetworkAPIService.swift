//
//  NetworkAPIService.swift
//  Vacones-AI
//
//  Created by Ximena Perez Escalante on 23/11/26.
//

import Foundation

enum HTTPMethod: String {
    case get = "GET", post = "POST", patch = "PATCH", put = "PUT", delete = "DELETE"
}

/// Cliente HTTP genérico para el backend de Vacones.
/// Agrega el token Bearer, codifica JSON en snake_case y traduce los errores HTTP a `APIError`.
final class NetworkAPIService {
    static let shared = NetworkAPIService()

    private let session: URLSession
    private let tokenStore: TokenStore
    private let baseURL: URL
    private let encoder: JSONEncoder
    private let decoder: JSONDecoder

    init(session: URLSession = .shared, tokenStore: TokenStore = .shared, baseURL: URL = APIConfig.baseURL) {
        self.session = session
        self.tokenStore = tokenStore
        self.baseURL = baseURL
        encoder = JSONEncoder()
        encoder.keyEncodingStrategy = .convertToSnakeCase
        decoder = JSONDecoder()
        decoder.keyDecodingStrategy = .convertFromSnakeCase
    }

    /// Petición con cuerpo JSON opcional.
    func request<T: Decodable>(
        _ method: HTTPMethod,
        _ path: String,
        query: [URLQueryItem] = [],
        body: (any Encodable)? = nil,
        authenticated: Bool = true,
        timeout: TimeInterval? = nil
    ) async throws -> T {
        var request = try makeRequest(method, path, query: query, authenticated: authenticated)
        if let timeout { request.timeoutInterval = timeout }
        if let body {
            request.setValue("application/json", forHTTPHeaderField: "Content-Type")
            request.httpBody = try encoder.encode(body)
        }
        return try await send(request)
    }

    /// Petición multipart (subida de fotos).
    func upload<T: Decodable>(_ path: String, form: MultipartFormData) async throws -> T {
        var request = try makeRequest(.post, path, query: [], authenticated: true)
        request.setValue(form.contentType, forHTTPHeaderField: "Content-Type")
        request.httpBody = form.finalized()
        return try await send(request)
    }

    /// Petición que devuelve los bytes tal cual (p. ej. una foto JPEG).
    func data(_ path: String, accept: String = "image/*") async throws -> Data {
        var request = try makeRequest(.get, path, query: [], authenticated: true)
        request.setValue(accept, forHTTPHeaderField: "Accept")
        let data: Data
        let response: URLResponse
        do {
            (data, response) = try await session.data(for: request)
        } catch {
            throw APIError.transport(error.localizedDescription)
        }
        guard let http = response as? HTTPURLResponse else { throw APIError.invalidResponse }
        guard (200..<300).contains(http.statusCode) else { throw APIError.from(status: http.statusCode, data: data) }
        return data
    }

    private func makeRequest(_ method: HTTPMethod, _ path: String, query: [URLQueryItem], authenticated: Bool) throws -> URLRequest {
        guard var components = URLComponents(url: baseURL.appendingPathComponent(path), resolvingAgainstBaseURL: false) else {
            throw APIError.invalidResponse
        }
        if !query.isEmpty { components.queryItems = query }
        guard let url = components.url else { throw APIError.invalidResponse }

        var request = URLRequest(url: url)
        request.httpMethod = method.rawValue
        request.setValue("application/json", forHTTPHeaderField: "Accept")
        if authenticated {
            guard let token = tokenStore.token else { throw APIError.unauthorized("Inicia sesión para continuar") }
            request.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
        }
        return request
    }

    private func send<T: Decodable>(_ request: URLRequest) async throws -> T {
        let data: Data
        let response: URLResponse
        do {
            (data, response) = try await session.data(for: request)
        } catch {
            throw APIError.transport(error.localizedDescription)
        }
        guard let http = response as? HTTPURLResponse else { throw APIError.invalidResponse }
        guard (200..<300).contains(http.statusCode) else { throw APIError.from(status: http.statusCode, data: data) }
        do {
            return try decoder.decode(T.self, from: data)
        } catch {
            throw APIError.decoding(String(describing: error))
        }
    }
}
