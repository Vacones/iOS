//
//  GreetingCard.swift
//  Vacones-AI
//
//  Created by Ximena Perez Escalante on 23/11/26.
//

import SwiftUI

/// Saludo del panel: "PANEL VETERINARIO / Hola, Dr. Carlos / resumen".
struct GreetingCard: View {
    private typealias CT = ColorTokens

    var overline: String
    var title: String
    var message: String

    var body: some View {
        VStack(alignment: .leading, spacing: Spacing.xs) {
            Text(overline)
                .font(Typography.labelBold)
                .tracking(0.6)
                .textCase(.uppercase)
                .foregroundStyle(CT.textBrandStrong)
            Text(title)
                .font(Typography.title1)
                .tracking(-0.6)
                .foregroundStyle(CT.textHeading)
            Text(message)
                .font(Typography.bodySmall)
                .foregroundStyle(CT.textSecondary)
        }
        .cardStyle(padding: 17)
    }
}

#Preview {
    GreetingCard(overline: "Panel veterinario", title: "Hola, Dr. Carlos",
                 message: "42 evaluaciones registradas en el rancho.")
        .padding()
}
