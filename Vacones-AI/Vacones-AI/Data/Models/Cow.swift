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

    /// Nombre a mostrar: el nombre si existe, si no el arete.
    var displayName: String { name?.isEmpty == false ? name! : "Arete \(earTag)" }
}

struct CreateCowRequest: Encodable {
    let earTag: String
    var name: String? = nil
    var breed: String? = nil
    var corralId: String? = nil
    var notes: String? = nil
}

/// Solo se envían los campos con valor.
struct UpdateCowRequest: Encodable {
    var earTag: String?
    var name: String?
    var breed: String?
    var corralId: String?
    var notes: String?
    var status: CowStatus?
}
