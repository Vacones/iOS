//
//  CowRowCard.swift
//  Vacones-AI
//
//  Created by Ximena Perez Escalante on 23/11/26.
//

import SwiftUI

/// Tarjeta compacta de una vaca con su último BCS (panel e historial).
/// Si el BCS necesita atención se dibuja la franja roja de la izquierda.
struct CowRowCard: View {
    private typealias CT = ColorTokens

    var name: String
    var earTag: String
    var subtitle: String
    var bcs: Double?
    var footnote: String? = nil
    /// Rancho y vaca, para descargar su foto. Sin ellos se muestra el ícono.
    var ranchId: String? = nil
    var cowId: String? = nil

    private var level: BCSLevel? { bcs.map(BCSLevel.init(bcs:)) }
    private var isAlert: Bool { level == .critical || level == .obese }

    var body: some View {
        HStack(spacing: Spacing.md) {
            CowAvatar(size: 48, ranchId: ranchId, cowId: cowId)
            VStack(alignment: .leading, spacing: 0) {
                HStack(spacing: 6) {
                    Text(name)
                        .font(Typography.title3)
                        .foregroundStyle(CT.textHeading)
                        .lineLimit(1)
                    Text(earTag.hasPrefix("#") ? earTag : "#\(earTag)")
                        .font(Typography.caption)
                        .fontWeight(.semibold)
                        .foregroundStyle(CT.textMuted)
                        .lineLimit(1)
                }
                Text(subtitle)
                    .font(Typography.label)
                    .fontWeight(.regular)
                    .foregroundStyle(CT.textSecondary)
                    .lineLimit(1)
                if let footnote {
                    Label(footnote, systemImage: "checkmark.seal")
                        .font(Typography.micro)
                        .foregroundStyle(CT.textSecondary)
                }
            }
            Spacer(minLength: Spacing.sm)
            VStack(alignment: .trailing, spacing: 0) {
                if let bcs, let level {
                    BCSValueLabel(bcs: bcs)
                    StatusTag(text: level.label, status: level.status.rawValue)
                } else {
                    Text("Sin BCS")
                        .font(Typography.caption)
                        .foregroundStyle(CT.textMuted)
                }
            }
        }
        .padding(.leading, isAlert ? Spacing.xs : 0)
        .cardStyle(border: isAlert ? CT.actionDestructive.opacity(0.3) : CT.borderSubtle)
        .overlay(alignment: .leading) {
            if isAlert {
                UnevenRoundedRectangle(topLeadingRadius: Radius.lg, bottomLeadingRadius: Radius.lg)
                    .fill(CT.actionDestructive)
                    .frame(width: 4)
            }
        }
    }
}

#Preview {
    VStack {
        CowRowCard(name: "Margarita", earTag: "MX-104", subtitle: "Corral 2 • Hace 2 horas", bcs: 3.2)
        CowRowCard(name: "La Pinta", earTag: "MX-089", subtitle: "Corral 1 • Hace 1 día", bcs: 2.4)
        CowRowCard(name: "Lucero", earTag: "MX-230", subtitle: "Corral 3", bcs: nil)
    }
    .padding()
    .background(ColorTokens.background)
}
