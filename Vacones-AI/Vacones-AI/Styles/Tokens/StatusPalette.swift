//
//  StatusPalette.swift
//  Vacones-AI
//
//  Created by Ximena Perez Escalante on 23/11/26.
//

import SwiftUI

/// Niveles de estado que usan StatusCircle, StatusTag y las tarjetas con alerta.
/// El valor `Int` es el mismo que reciben `StatusCircle(color:)` y `StatusTag(status:)`.
enum StatusLevel: Int {
    case success = 0
    case warning = 1
    case attention = 2
    case error = 3
    case neutral = 4

    private typealias CT = ColorTokens

    /// Punto o barra de color.
    var solid: Color {
        switch self {
        case .success:   CT.successSolid
        case .warning:   CT.warningSolid
        case .attention: CT.attentionSolid
        case .error:     CT.errorSolid
        case .neutral:   CT.textTertiary
        }
    }

    var background: Color {
        switch self {
        case .success:   CT.successBackground
        case .warning:   CT.warningBackground
        case .attention: CT.attentionBackground
        case .error:     CT.errorBackground
        case .neutral:   CT.surfaceMuted
        }
    }

    var border: Color {
        switch self {
        case .success:   ColorPrimitives.green100
        case .warning:   CT.warningBorder
        case .attention: CT.attentionBorder
        case .error:     CT.errorBorder
        case .neutral:   CT.borderDefault
        }
    }

    /// Texto sobre `background`.
    var foreground: Color {
        switch self {
        case .success:   CT.successText
        case .warning:   CT.warningForeground
        case .attention: CT.attentionForeground
        case .error:     CT.errorText
        case .neutral:   CT.textSecondary
        }
    }

    /// Color del número de BCS cuando no es el color normal de texto.
    var emphasis: Color {
        switch self {
        case .error: CT.actionDestructive
        case .warning: CT.warningForeground
        case .attention: CT.attentionForeground
        default: CT.textHeading
        }
    }
}

extension BCSLevel {
    var status: StatusLevel {
        switch self {
        case .critical: .error
        case .thin:     .warning
        case .optimal:  .success
        case .heavy:    .attention
        case .obese:    .error
        }
    }
}
