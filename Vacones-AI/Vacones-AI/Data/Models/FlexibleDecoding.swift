//
//  FlexibleDecoding.swift
//  Vacones-AI
//
//  Created by Ximena Perez Escalante on 23/11/26.
//

import Foundation

/// PostgreSQL devuelve las columnas `numeric` (BCS, promedios) como texto, p. ej. "3.25".
/// Estas ayudas aceptan número o texto.
extension KeyedDecodingContainer {
    func decodeFlexibleDouble(forKey key: Key) throws -> Double {
        if let value = try? decode(Double.self, forKey: key) { return value }
        let text = try decode(String.self, forKey: key)
        guard let value = Double(text) else {
            throw DecodingError.dataCorruptedError(forKey: key, in: self, debugDescription: "No es un número: \(text)")
        }
        return value
    }

    func decodeFlexibleDoubleIfPresent(forKey key: Key) throws -> Double? {
        guard contains(key), try !decodeNil(forKey: key) else { return nil }
        return try decodeFlexibleDouble(forKey: key)
    }
}

/// Respuesta vacía o que no necesitamos leer.
struct EmptyResponse: Decodable {}
