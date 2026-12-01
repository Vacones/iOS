//
//  BCSValueLabel.swift
//  Vacones-AI
//
//  Created by Ximena Perez Escalante on 23/11/26.
//

import SwiftUI

/// Número de BCS grande con su unidad ("3.2 BCS" o "3.25 / 5.0").
struct BCSValueLabel: View {
    private typealias CT = ColorTokens

    enum Style { case compact, scale, hero }

    var bcs: Double
    var style: Style = .compact

    private var level: BCSLevel { BCSLevel(bcs: bcs) }

    private var valueFont: Font {
        switch style {
        case .compact: Typography.metricSmall
        case .scale:   Typography.metric
        case .hero:    Typography.display
        }
    }

    private var valueText: String {
        style == .compact ? String(format: "%.1f", bcs) : String(format: "%.2f", bcs)
    }

    private var valueColor: Color {
        if style == .hero { return CT.textBrandStrong }
        return level == .critical || level == .obese ? CT.actionDestructive : CT.textHeading
    }

    var body: some View {
        HStack(alignment: .firstTextBaseline, spacing: style == .compact ? Spacing.xxs : Spacing.xs) {
            Text(valueText)
                .font(valueFont)
                .foregroundStyle(valueColor)
            Text(style == .compact ? "BCS" : "/ 5.0")
                .font(style == .hero ? Typography.title2 : Typography.captionRegular)
                .fontWeight(style == .compact ? .regular : .bold)
                .foregroundStyle(style == .hero ? CT.textSecondary : CT.textMuted)
        }
    }
}

#Preview {
    VStack(alignment: .leading) {
        BCSValueLabel(bcs: 3.2)
        BCSValueLabel(bcs: 2.4)
        BCSValueLabel(bcs: 3.25, style: .scale)
        BCSValueLabel(bcs: 3.25, style: .hero)
    }
}
