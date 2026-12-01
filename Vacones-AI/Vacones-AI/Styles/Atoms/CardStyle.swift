//
//  CardStyle.swift
//  Vacones-AI
//
//  Created by Ximena Perez Escalante on 23/11/26.
//

import SwiftUI

/// Fondo blanco y borde fino de 1 pt, sin sombra
struct CardStyle: ViewModifier {
    private typealias CT = ColorTokens

    var padding: CGFloat = 15
    var cornerRadius: CGFloat = 13
    var border: Color = CT.borderSubtle
    var background: Color = CT.surface

    func body(content: Content) -> some View {
        content
            .padding(padding)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(background, in: RoundedRectangle(cornerRadius: cornerRadius))
            .overlay(RoundedRectangle(cornerRadius: cornerRadius).strokeBorder(border, lineWidth: 1))
    }
}

extension View {
    func cardStyle(padding: CGFloat = 15,
                   cornerRadius: CGFloat = 13,
                   border: Color = ColorTokens.borderSubtle,
                   background: Color = ColorTokens.surface) -> some View {
        modifier(CardStyle(padding: padding, cornerRadius: cornerRadius, border: border, background: background))
    }
}

#Preview {
    Text("Tarjeta")
        .cardStyle()
        .padding()
        .background(ColorTokens.background)
}
