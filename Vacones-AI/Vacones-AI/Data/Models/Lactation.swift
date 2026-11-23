//
//  Lactation.swift
//  Vacones-AI
//
//  Created by Ximena Perez Escalante on 23/11/26.
//

import Foundation

struct Lactation: Codable, Identifiable, Equatable {
    let id: String
    let calvingDate: String
    /// nil mientras la lactancia sigue abierta.
    let endedOn: String?
    let createdAt: String?
    let ranchId: String
    let cowId: String

    var isOpen: Bool { endedOn == nil }
}

struct CreateLactationRequest: Encodable {
    /// Formato yyyy-MM-dd
    let calvingDate: String
}

struct EndLactationRequest: Encodable {
    /// Formato yyyy-MM-dd
    let endedOn: String
}
