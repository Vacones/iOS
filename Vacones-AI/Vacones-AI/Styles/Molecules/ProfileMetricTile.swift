//
//  ProfileMetricTile.swift
//  Vacones-AI
//
//  Created by Ximena Perez Escalante on 26/11/26.
//

import SwiftUI

/// Métrica del perfil: ícono arriba, valor grande y etiqueta corta ("1,240 Vacas Monitoreadas").
struct ProfileMetricTile: View {
    private typealias CT = ColorTokens

    var systemImage: String
    var value: String
    var label: String
    var isHighlighted = false

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            Image(systemName: systemImage)
                .font(.system(size: 16, weight: .semibold))
                .foregroundStyle(CT.textBrandStrong)
                .frame(height: 18, alignment: .leading)
            Spacer(minLength: Spacing.sm)
            VStack(alignment: .leading, spacing: Spacing.xxs) {
                Text(value)
                    .font(Typography.metricSmall)
                    .foregroundStyle(isHighlighted ? CT.textBrandStrong : CT.textHeading)
                    .lineLimit(1)
                    .minimumScaleFactor(0.7)
                Text(label)
                    .font(.system(size: 10, weight: .regular))
                    .foregroundStyle(CT.textSecondary)
                    .lineLimit(2)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .frame(maxWidth: .infinity, minHeight: 78, maxHeight: .infinity, alignment: .topLeading)
        .cardStyle(padding: 13)
    }
}

#Preview {
    HStack(spacing: Spacing.sm) {
        ProfileMetricTile(systemImage: "eye", value: "1,240", label: "Vacas\nMonitoreadas")
        ProfileMetricTile(systemImage: "brain.head.profile", value: "380", label: "Diagnósticos IA", isHighlighted: true)
    }
    .padding()
}
