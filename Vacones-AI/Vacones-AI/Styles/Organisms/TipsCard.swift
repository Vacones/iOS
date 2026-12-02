//
//  TipsCard.swift
//  Vacones-AI
//
//  Created by Ximena Perez Escalante on 23/11/26.
//

import SwiftUI

/// "Recomendaciones para máxima precisión", plegable.
struct TipsCard: View {
    private typealias CT = ColorTokens

    var title: String = "Recomendaciones para máxima precisión"
    var tips: [(title: String, detail: String)]
    @State var isExpanded = true

    var body: some View {
        VStack(alignment: .leading, spacing: Spacing.md) {
            Button {
                withAnimation(.snappy) { isExpanded.toggle() }
            } label: {
                HStack(spacing: Spacing.md) {
                    IconBadge(systemName: "lightbulb", size: 32)
                    Text(title)
                        .font(Typography.bodyStrong)
                        .foregroundStyle(CT.textHeading)
                        .multilineTextAlignment(.leading)
                    Spacer()
                    Image(systemName: isExpanded ? "chevron.up" : "chevron.down")
                        .foregroundStyle(CT.textSecondary)
                }
            }
            .buttonStyle(.plain)

            if isExpanded {
                Divider().overlay(CT.borderSubtle)
                ForEach(Array(tips.enumerated()), id: \.offset) { index, tip in
                    HStack(alignment: .top, spacing: Spacing.sm) {
                        Text("\(index + 1)")
                            .font(Typography.micro)
                            .foregroundStyle(CT.textHeading)
                            .frame(width: 18, height: 18)
                            .background(CT.surfaceInfo, in: RoundedRectangle(cornerRadius: Radius.xs))
                        Text("\(Text(tip.title + ":").bold()) \(tip.detail)")
                            .font(Typography.bodySmall)
                            .foregroundStyle(CT.textSecondary)
                    }
                }
            }
        }
        .cardStyle()
    }
}

#Preview {
    TipsCard(tips: [("Perfil limpio", "Que el costado del animal esté visible."),
                    ("Sin sombras duras", "Evita sombras sobre las costillas.")])
        .padding()
}
