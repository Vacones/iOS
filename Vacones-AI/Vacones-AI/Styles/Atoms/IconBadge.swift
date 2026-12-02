//
//  IconBadge.swift
//  Vacones-AI
//
//  Created by Ximena Perez Escalante on 23/11/26.
//

import SwiftUI

/// Ícono SF Symbols dentro de un cuadro redondeado (KPIs, filas de ajustes, encabezados).
struct IconBadge: View {
    private typealias CT = ColorTokens

    var systemName: String
    var tint: Color = CT.textBrand
    var background: Color = CT.surfaceMuted
    var size: CGFloat = 28
    var cornerRadius: CGFloat = Radius.md

    var body: some View {
        Image(systemName: systemName)
            .font(.system(size: size * 0.5, weight: .semibold))
            .foregroundStyle(tint)
            .frame(width: size, height: size)
            .background(background, in: RoundedRectangle(cornerRadius: cornerRadius))
    }
}

#Preview {
    HStack {
        IconBadge(systemName: "pawprint.fill")
        IconBadge(systemName: "exclamationmark.triangle.fill",
                  tint: ColorTokens.actionDestructive, background: ColorTokens.errorBackground)
        IconBadge(systemName: "pawprint.fill", tint: .white,
                  background: ColorTokens.actionPrimary, size: 36, cornerRadius: Radius.lg)
    }
}
