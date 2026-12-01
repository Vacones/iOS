//
//  TrendPill.swift
//  Vacones-AI
//
//  Created by Ximena Perez Escalante on 23/11/26.
//

import SwiftUI

/// Cambio de BCS respecto a la evaluación anterior ("+0.15 progreso", "-0.30", "Estable").
struct TrendPill: View {
    private typealias CT = ColorTokens

    var delta: Double?

    private var content: (icon: String?, text: String, fg: Color, bg: Color) {
        guard let delta else { return (nil, "Sin cambios", CT.textMuted, .clear) }
        if abs(delta) < 0.01 { return ("arrow.right", "Estable", CT.textSecondary, CT.surfaceInfo) }
        if delta > 0 {
            return ("arrow.up.right", String(format: "+%.2f progreso", delta), CT.successText, CT.successBackground)
        }
        return ("arrow.down.right", String(format: "%.2f", delta), CT.warningForeground, CT.warningBackground)
    }

    var body: some View {
        let c = content
        HStack(spacing: Spacing.xs) {
            if let icon = c.icon {
                Image(systemName: icon).font(.system(size: 9, weight: .bold))
            }
            Text(c.text)
                .font(Typography.caption)
                .fontWeight(.semibold)
        }
        .foregroundStyle(c.fg)
        .padding(.horizontal, c.icon == nil ? 0 : Spacing.sm)
        .padding(.vertical, Spacing.xxs)
        .background(c.bg, in: RoundedRectangle(cornerRadius: Radius.sm))
    }
}

#Preview {
    VStack {
        TrendPill(delta: 0.15)
        TrendPill(delta: -0.3)
        TrendPill(delta: 0)
        TrendPill(delta: nil)
    }
}
