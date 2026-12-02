//
//  BCSBadge.swift
//  Vacones-AI
//
//  Created by Ximena Perez Escalante on 23/11/26.
//

import SwiftUI

/// Pastilla "BCS 3.25" con la clasificación debajo (tarjetas de Mi Ganado).
struct BCSBadge: View {
    var bcs: Double

    private var level: BCSLevel { BCSLevel(bcs: bcs) }

    var body: some View {
        VStack(alignment: .trailing, spacing: Spacing.xxs) {
            HStack(spacing: 6) {
                StatusCircle(color: level.status.rawValue, size: 8)
                Text("BCS \(bcs, specifier: "%.2f")")
                    .font(Typography.labelBold)
                    .tracking(0.3)
            }
            .foregroundStyle(level.status.foreground)
            .padding(.horizontal, 11)
            .padding(.vertical, 5)
            .background(level.status.background, in: Capsule())
            .overlay(Capsule().stroke(level.status.border, lineWidth: 1))

            Text(level.label)
                .font(Typography.caption)
                .fontWeight(.semibold)
                .foregroundStyle(level.status.foreground)
        }
    }
}

#Preview {
    VStack {
        BCSBadge(bcs: 3.25)
        BCSBadge(bcs: 2.4)
        BCSBadge(bcs: 3.9)
    }
}
