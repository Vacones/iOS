//
//  Cow.swift
//  Vacones-AI
//
//  Created by Ximena Perez Escalante on 23/11/26.
//

import Foundation

enum CowStatus: String, Codable, CaseIterable {
    case active, archived
}

struct Cow: Codable, Identifiable, Equatable, Hashable {
    let id: String
    let name: String?
    let earTag: String
    let breed: String?
    let status: CowStatus
    let notes: String?
    let createdAt: String?
    let corralId: String?
    /// Solo viene en el listado (`GET /cows`).
    let corralName: String?
    let ranchId: String?
    /// `yyyy-MM-dd`; la edad la calcula el backend en `ageMonths`.
    let birthDate: String?
    let ageMonths: Int?
    let weightKg: Double?
    let weightMeasuredOn: String?
    /// Días en leche de la lactancia abierta, si hay una.
    let daysInMilk: Int?

    /// Nombre a mostrar: el nombre si existe, si no "Vaca" y el arete (igual que en Android).
    var displayName: String { name?.isEmpty == false ? name! : "Vaca \(earTag)" }

    enum CodingKeys: String, CodingKey {
        case id, name, earTag, breed, status, notes, createdAt, corralId, corralName, ranchId
        case birthDate, ageMonths, weightKg, weightMeasuredOn, daysInMilk
    }

    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        id = try c.decode(String.self, forKey: .id)
        name = try c.decodeIfPresent(String.self, forKey: .name)
        earTag = try c.decode(String.self, forKey: .earTag)
        breed = try c.decodeIfPresent(String.self, forKey: .breed)
        status = (try? c.decode(CowStatus.self, forKey: .status)) ?? .active
        notes = try c.decodeIfPresent(String.self, forKey: .notes)
        createdAt = try c.decodeIfPresent(String.self, forKey: .createdAt)
        corralId = try c.decodeIfPresent(String.self, forKey: .corralId)
        corralName = try c.decodeIfPresent(String.self, forKey: .corralName)
        ranchId = try c.decodeIfPresent(String.self, forKey: .ranchId)
        birthDate = (try? c.decodeIfPresent(String.self, forKey: .birthDate)).flatMap { $0.map { String($0.prefix(10)) } }
        ageMonths = try? c.decodeIfPresent(Int.self, forKey: .ageMonths)
        weightKg = try? c.decodeFlexibleDoubleIfPresent(forKey: .weightKg)
        weightMeasuredOn = (try? c.decodeIfPresent(String.self, forKey: .weightMeasuredOn)).flatMap { $0.map { String($0.prefix(10)) } }
        daysInMilk = try? c.decodeIfPresent(Int.self, forKey: .daysInMilk)
    }
}

struct CreateCowRequest: Encodable {
    let earTag: String
    var name: String? = nil
    var breed: String? = nil
    var corralId: String? = nil
    var notes: String? = nil
    var birthDate: String? = nil
    var weightKg: Double? = nil
    var weightMeasuredOn: String? = nil
}

/// Solo se envían los campos con valor.
struct UpdateCowRequest: Encodable {
    var earTag: String?
    var name: String?
    var breed: String?
    var corralId: String?
    var notes: String?
    var status: CowStatus?
    var birthDate: String?
    var weightKg: Double?
    var weightMeasuredOn: String?
}

/// Datos del formulario "Registrar vaca" / "Editar vaca" (igual que `CowFormData` en Android).
struct CowForm: Equatable {
    var earTag = ""
    var name = ""
    var corralId: String?
    var notes = ""
    var birthDate = ""
    var weight = ""
    var weightMeasuredOn = ""

    init() {}

    init(cow: Cow) {
        earTag = cow.earTag
        name = cow.name ?? ""
        corralId = cow.corralId
        notes = cow.notes ?? ""
        birthDate = cow.birthDate ?? ""
        weight = cow.weightKg.map { DisplayFormat.number($0) } ?? ""
        weightMeasuredOn = cow.weightMeasuredOn ?? ""
    }

    var parsedWeight: Double? {
        Double(Validation.trimmed(weight).replacingOccurrences(of: ",", with: "."))
    }

    /// Mismas reglas que el formulario de Android. `nil` si todo está bien.
    var validationError: String? {
        let weightText = Validation.trimmed(weight)
        if !weightText.isEmpty, (parsedWeight ?? 0) <= 0 || !(parsedWeight ?? 0).isFinite {
            return "Escribe un peso válido mayor que cero."
        }
        let dates = [birthDate, weightMeasuredOn].map(Validation.trimmed).filter { !$0.isEmpty }
        if dates.contains(where: { DisplayFormat.apiDay($0) == nil }) {
            return "Usa fechas válidas con formato AAAA-MM-DD."
        }
        if !Validation.trimmed(weightMeasuredOn).isEmpty && weightText.isEmpty {
            return "Agrega el peso antes de indicar la fecha del pesaje."
        }
        return nil
    }

    private func optional(_ text: String) -> String? {
        let value = Validation.trimmed(text)
        return value.isEmpty ? nil : value
    }

    var createRequest: CreateCowRequest {
        CreateCowRequest(earTag: Validation.trimmed(earTag), name: optional(name), breed: Cow.defaultBreed,
                         corralId: corralId, notes: optional(notes), birthDate: optional(birthDate),
                         weightKg: parsedWeight, weightMeasuredOn: optional(weightMeasuredOn))
    }

    var updateRequest: UpdateCowRequest {
        UpdateCowRequest(earTag: Validation.trimmed(earTag), name: optional(name), breed: nil,
                         corralId: corralId, notes: optional(notes), status: nil,
                         birthDate: optional(birthDate), weightKg: parsedWeight,
                         weightMeasuredOn: optional(weightMeasuredOn))
    }
}

extension Cow {
    /// Raza que se asigna al registrar una vaca; la app no la pide (igual que Android).
    static let defaultBreed = "Holstein Friesian"

    /// Último BCS ≤ 2.75 (flaca) o > 3.75 (alto): se marca para revisar, como en Android.
    static func needsReview(_ bcs: Double) -> Bool { bcs <= BCSLevel.lowThreshold || bcs > BCSLevel.modelUpperLimit }
}
