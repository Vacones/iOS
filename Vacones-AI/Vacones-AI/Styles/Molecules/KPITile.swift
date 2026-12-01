//
//  KPITile.swift
//  Vacones-AI
//
//  Created by Ximena Perez Escalante on 23/11/26.
//

import SwiftUI

/// Tarjeta de métrica del panel: título, ícono, valor grande y pie opcional.
struct KPITile<Footer: View>: View {
    private typealias CT = ColorTokens

    var title: String
    var systemImage: String
    var value: String
    var suffix: String? = nil
    var isAlert = false
    @ViewBuilder var footer: () -> Footer

    var body: some View {
        VStack(alignment: .leading, spacing: Spacing.sm) {
            HStack {
                Text(title)
                    .font(Typography.label)
                    .tracking(0.3)
                    .foregroundStyle(CT.textSecondary)
                Spacer(minLength: Spacing.xs)
                IconBadge(systemName: systemImage,
                          tint: isAlert ? CT.actionDestructive : CT.textBrand,
                          background: isAlert ? CT.errorBackground : CT.surfaceMuted)
            }
            HStack(alignment: .firstTextBaseline, spacing: Spacing.xs) {
                Text(value)
                    .font(Typography.metric)
                    .foregroundStyle(isAlert ? CT.actionDestructive : CT.textHeading)
                if let suffix {
                    Text(suffix)
                        .font(Typography.caption)
                        .tracking(0.55)
                        .foregroundStyle(CT.textMuted)
                }
            }
            footer()
        }
        .frame(maxHeight: .infinity, alignment: .top)
        .cardStyle()
    }
}

extension KPITile where Footer == EmptyView {
    init(title: String, systemImage: String, value: String, suffix: String? = nil, isAlert: Bool = false) {
        self.init(title: title, systemImage: systemImage, value: value, suffix: suffix, isAlert: isAlert) { EmptyView() }
    }
}

#Preview {
    HStack {
        KPITile(title: "Total Ganado", systemImage: "pawprint.fill", value: "148") {
            PillLabel(text: "12 corrales", foreground: ColorTokens.successStrong,
                      background: ColorTokens.focusRing.opacity(0.4), font: Typography.micro)
        }
        KPITile(title: "Atención", systemImage: "exclamationmark.triangle.fill",
                value: "3", suffix: "vacas", isAlert: true)
    }
    .padding()
}
