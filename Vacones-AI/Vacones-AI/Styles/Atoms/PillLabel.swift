//
//  PillLabel.swift
//  Vacones-AI
//
//  Created by Ximena Perez Escalante on 23/11/26.
//

import SwiftUI

/// Etiqueta en cápsula sin punto de estado ("Hoy", "Activa", "Dueño", contadores).
struct PillLabel: View {
    private typealias CT = ColorTokens

    var text: String
    var foreground: Color = CT.textSecondary
    var background: Color = CT.surfaceInfo
    var font: Font = Typography.labelBold

    var body: some View {
        Text(text)
            .font(font)
            .foregroundStyle(foreground)
            .lineLimit(1)
            .padding(.horizontal, Spacing.sm)
            .padding(.vertical, Spacing.xxs)
            .background(background, in: Capsule())
    }
}

#Preview {
    HStack {
        PillLabel(text: "Hoy")
        PillLabel(text: "Activa", foreground: ColorTokens.textBrandStrong)
    }
}
