//
//  BCSLevel.swift
//  Vacones-AI
//
//  Created by Ximena Perez Escalante on 23/11/26.
//

import Foundation

/// Clasificación de la condición corporal (escala 1 a 5) que se muestra en la app.
/// El backend marca como "BCS bajo" las evaluaciones ≤ 2.75.
enum BCSLevel {
    case critical   // < 2.5
    case thin       // 2.5 a 2.99
    case optimal    // 3.0 a 3.5
    case heavy      // 3.51 a 3.99
    case obese      // ≥ 4.0

    static let optimalRange: ClosedRange<Double> = 3.0...3.5
    static let lowThreshold = 2.75
    /// Valor máximo que devuelve el modelo. Con este valor el BCS real podría ser mayor.
    static let modelUpperLimit = 3.75

    init(bcs: Double) {
        switch bcs {
        case ..<2.5:  self = .critical
        case ..<3.0:  self = .thin
        case ...3.5:  self = .optimal
        case ..<4.0:  self = .heavy
        default:      self = .obese
        }
    }

    var label: String {
        switch self {
        case .critical: "Atención"
        case .thin:     "Delgada"
        case .optimal:  "Óptimo"
        case .heavy:    "Sobrepeso leve"
        case .obese:    "Obesa"
        }
    }

    /// Requiere revisión del veterinario.
    var needsAttention: Bool { self != .optimal }

    static func isLow(_ bcs: Double) -> Bool { bcs <= lowThreshold }

    /// El modelo llegó a su tope (3.75): el BCS real podría ser mayor.
    static func mayBeHigher(_ bcs: Double) -> Bool { bcs >= modelUpperLimit - 0.001 }
}
