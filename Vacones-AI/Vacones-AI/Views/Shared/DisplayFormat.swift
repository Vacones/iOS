//
//  DisplayFormat.swift
//  Vacones-AI
//
//  Created by Ximena Perez Escalante on 23/11/26.
//

import Foundation

/// Formatos de fecha y texto que comparten las pantallas.
enum DisplayFormat {
    private static let locale = Locale(identifier: "es_MX")

    private static let isoFractional: ISO8601DateFormatter = {
        let f = ISO8601DateFormatter()
        f.formatOptions = [.withInternetDateTime, .withFractionalSeconds]
        return f
    }()

    private static let iso = ISO8601DateFormatter()

    private static let dayOnly: DateFormatter = {
        let f = DateFormatter()
        f.calendar = Calendar(identifier: .gregorian)
        f.locale = Locale(identifier: "en_US_POSIX")
        f.dateFormat = "yyyy-MM-dd"
        return f
    }()

    /// Acepta fechas ISO 8601 (con o sin milisegundos) y `yyyy-MM-dd`.
    static func date(_ text: String?) -> Date? {
        guard let text, !text.isEmpty else { return nil }
        return isoFractional.date(from: text) ?? iso.date(from: text) ?? dayOnly.date(from: String(text.prefix(10)))
    }

    /// "Hace 2 horas"
    static func relative(_ date: Date?) -> String? {
        guard let date else { return nil }
        let f = RelativeDateTimeFormatter()
        f.locale = locale
        f.unitsStyle = .full
        let text = f.localizedString(for: date, relativeTo: .now)
        return text.prefix(1).uppercased() + text.dropFirst()
    }

    /// "14 oct 2024"
    static func shortDate(_ date: Date?) -> String? {
        date?.formatted(.dateTime.day().month(.abbreviated).year().locale(locale))
    }

    /// "14 oct 2024 • 10:45"
    static func dateTime(_ date: Date?) -> String? {
        date?.formatted(.dateTime.day().month(.abbreviated).year().hour().minute().locale(locale))
    }

    /// "Ayer • 23 octubre 2024" para agrupar el historial.
    static func sectionTitle(_ date: Date) -> String {
        let calendar = Calendar.current
        let day = date.formatted(.dateTime.day().month(.wide).year().locale(locale))
        if calendar.isDateInToday(date) { return "Hoy • \(day)" }
        if calendar.isDateInYesterday(date) { return "Ayer • \(day)" }
        return day
    }

    static func days(since date: Date?, until end: Date = .now) -> Int? {
        guard let date else { return nil }
        return Calendar.current.dateComponents([.day], from: date, to: end).day
    }

    static func bcs(_ value: Double) -> String { String(format: "%.2f", value) }

    /// "480.5" sin ceros de más (peso en kg).
    static func number(_ value: Double) -> String {
        value.formatted(.number.precision(.fractionLength(0...1)).locale(Locale(identifier: "en_US")).grouping(.never))
    }

    /// Valida un día `AAAA-MM-DD` escrito a mano.
    static func apiDay(_ text: String) -> Date? {
        guard text.count == 10, let date = dayOnly.date(from: text), dayOnly.string(from: date) == text else { return nil }
        return date
    }

    /// "Hace 5 minutos", "Hace 2 horas", "Hace 3 días"
    static func relativeShort(_ date: Date?) -> String {
        guard let date else { return "Sin fecha" }
        let minutes = max(0, Int(Date.now.timeIntervalSince(date) / 60))
        switch minutes {
        case ..<1: return "Hace un momento"
        case ..<60: return "Hace \(minutes) \(minutes == 1 ? "minuto" : "minutos")"
        case ..<1440:
            let hours = minutes / 60
            return "Hace \(hours) \(hours == 1 ? "hora" : "horas")"
        default:
            let days = minutes / 1440
            return "Hace \(days) \(days == 1 ? "día" : "días")"
        }
    }

    /// "14 oct 2024, 10:45 a. m." .
    static func assessmentDate(_ date: Date?) -> String? {
        date?.formatted(.dateTime.day().month(.abbreviated).year().hour().minute().locale(locale))
    }

    /// "14 oct"
    static func dayMonth(_ date: Date?) -> String? {
        date?.formatted(.dateTime.day().month(.abbreviated).locale(locale))
    }

    /// "HOY • 23 OCTUBRE 2024" para agrupar el historial .
    static func historyGroupTitle(_ date: Date) -> String {
        let calendar = Calendar.current
        let today = calendar.startOfDay(for: .now)
        let day = calendar.startOfDay(for: date)
        let prefix: String
        if day == today { prefix = "HOY" }
        else if calendar.isDateInYesterday(date) { prefix = "AYER" }
        else if let weekAgo = calendar.date(byAdding: .day, value: -7, to: today), day >= weekAgo { prefix = "ESTA SEMANA" }
        else { prefix = "SEMANA PASADA" }
        let text = date.formatted(.dateTime.day().month(.wide).year().locale(locale))
        return "\(prefix) • \(text.uppercased(with: locale))"
    }
}

extension RanchRole {
    var displayName: String {
        switch self {
        case .owner:   "Propietario"
        case .manager: "Encargado"
        case .worker:  "Trabajador"
        case .viewer:  "Consulta"
        }
    }
}

extension Error {
    /// Mensaje para la UI; `nil` si la tarea solo se canceló (p. ej. al salir de la pantalla).
    var userMessage: String? {
        if self is CancellationError { return nil }
        if let urlError = self as? URLError, urlError.code == .cancelled { return nil }
        return localizedDescription
    }
}
