//
//  Validation.swift
//  Vacones-AI
//
//  Created by Ximena Perez Escalante on 23/11/26.
//

import Foundation

/// Validaciones locales que reflejan las reglas del backend,
/// para mostrar el error antes de hacer la petición.
enum Validation {
    static func trimmed(_ value: String) -> String {
        value.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    static func requireText(_ value: String, field: String, max: Int = 120) throws -> String {
        let text = trimmed(value)
        guard !text.isEmpty else { throw APIError.validation("\(field) es obligatorio") }
        guard text.count <= max else { throw APIError.validation("\(field) admite máximo \(max) caracteres") }
        return text
    }

    /// Texto opcional: vacío se convierte en nil.
    static func optionalText(_ value: String?, field: String, max: Int = 2000) throws -> String? {
        guard let value else { return nil }
        let text = trimmed(value)
        guard !text.isEmpty else { return nil }
        guard text.count <= max else { throw APIError.validation("\(field) admite máximo \(max) caracteres") }
        return text
    }

    static func email(_ value: String) throws -> String {
        let email = trimmed(value).lowercased()
        let pattern = #"^[^\s@]+@[^\s@]+\.[^\s@]+$"#
        guard email.range(of: pattern, options: .regularExpression) != nil, email.count <= 254 else {
            throw APIError.validation("Escribe un correo válido")
        }
        return email
    }

    static func newPassword(_ value: String) throws -> String {
        guard value.count >= APIConfig.passwordMinLength else {
            throw APIError.validation("La contraseña debe tener al menos \(APIConfig.passwordMinLength) caracteres")
        }
        guard value.count <= APIConfig.passwordMaxLength else {
            throw APIError.validation("La contraseña admite máximo \(APIConfig.passwordMaxLength) caracteres")
        }
        return value
    }

    /// Fecha en formato yyyy-MM-dd, que es lo que espera el backend.
    static func apiDate(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.calendar = Calendar(identifier: .gregorian)
        formatter.locale = Locale(identifier: "en_US_POSIX")
        formatter.timeZone = .current
        formatter.dateFormat = "yyyy-MM-dd"
        return formatter.string(from: date)
    }
}
