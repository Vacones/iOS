//
//  InfoTile.swift
//  Vacones-AI
//
//  Created by Ximena Perez Escalante on 23/11/26.
//

import SwiftUI

/// Dato de la ficha de la vaca: ícono + etiqueta arriba, valor abajo.
struct InfoTile: View {
    private typealias CT = ColorTokens

    var systemImage: String
    var label: String
    var value: String

    var body: some View {
        VStack(alignment: .leading, spacing: Spacing.xs) {
            Label {
                Text(label)
            } icon: {
                Image(systemName: systemImage)
            }
            .labelStyle(.titleAndIcon)
            .font(Typography.caption)
            .foregroundStyle(CT.textSecondary)

            Text(value)
                .font(.system(size: 18, weight: .semibold))
                .foregroundStyle(CT.textHeading)
                .lineLimit(2)
                .minimumScaleFactor(0.8)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(11)
        .background(CT.surfaceMuted, in: RoundedRectangle(cornerRadius: Radius.md))
        .overlay(RoundedRectangle(cornerRadius: Radius.md).stroke(CT.borderSubtle, lineWidth: 1))
    }
}

#Preview {
    InfoTile(systemImage: "pawprint.fill", label: "Raza", value: "Holstein Friesian")
        .padding()
}
