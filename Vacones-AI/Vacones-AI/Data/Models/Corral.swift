//
//  Corral.swift
//  Vacones-AI
//
//  Created by Ximena Perez Escalante on 23/11/26.
//

import Foundation

struct Corral: Codable, Identifiable, Equatable, Hashable {
    let id: String
    let ranchId: String
    let name: String
    let createdAt: String?
}

struct CorralRequest: Encodable {
    let name: String
}
