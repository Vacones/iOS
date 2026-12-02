//
//  StatusPill.swift
//  Vacones-AI
//
//  Created by Ximena Perez Escalante on 01/12/26.
//

import SwiftUI

/// Cápsula de estado con punto ("En rango", "Atención", "BCS 3.25"), como en Android.
struct StatusPill: View {
    enum Tone {
        /// Verde: en rango.
        case ok
        /// Rojo: BCS bajo que necesita atención.
        case alert
        /// Naranja: revisar (delgada o BCS alto).
        case review
        /// Verde de la marca sobre menta (historial "Óptimo").
        case brand
    }

    var text: String
    var tone: Tone = .ok
    var fontSize: CGFloat = 10
    var showsDot = true
    var bordered = true

    private var colors: (fg: Color, bg: Color, border: Color) {
        switch tone {
        case .ok:     (Color(hex: 0x007153), Color(hex: 0xE9FFF2), Color(hex: 0xA6ECCB))
        case .alert:  (Color(hex: 0xB62626), Color(hex: 0xFFF0F0), Color(hex: 0xF4B5B5))
        case .review: (Color(hex: 0xB84A1A), Color(hex: 0xFFF5E6), Color(hex: 0xFFD588))
        case .brand:  (ColorTokens.actionPrimary, Color(hex: 0xE8F6EB), .clear)
        }
    }

    var body: some View {
        let c = colors
        Text(showsDot ? "● \(text)" : text)
            .font(.system(size: fontSize, weight: .bold))
            .foregroundStyle(c.fg)
            .lineLimit(1)
            .padding(.horizontal, 7)
            .padding(.vertical, 4)
            .background(c.bg, in: Capsule())
            .overlay(Capsule().strokeBorder(bordered ? c.border : .clear, lineWidth: 1))
    }
}

#Preview {
    VStack {
        StatusPill(text: "En rango")
        StatusPill(text: "Atención", tone: .alert)
        StatusPill(text: "BCS 2.50", tone: .review, fontSize: 11)
    }
}
