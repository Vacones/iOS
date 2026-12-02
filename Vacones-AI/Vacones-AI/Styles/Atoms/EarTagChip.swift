//
//  EarTagChip.swift
//  Vacones-AI
//
//  Created by Ximena Perez Escalante on 23/11/26.
//

import SwiftUI

/// Número de arete en fuente monoespaciada, p. ej. "#MX-104".
struct EarTagChip: View {
    private typealias CT = ColorTokens

    var earTag: String

    private var text: String { earTag.hasPrefix("#") ? earTag : "#\(earTag)" }

    var body: some View {
        Text(text)
            .font(Typography.mono)
            .tracking(0.55)
            .foregroundStyle(CT.textHeading)
            .lineLimit(1)
            .padding(.horizontal, 6)
            .padding(.vertical, Spacing.xxs)
            .background(CT.surfaceInfo, in: RoundedRectangle(cornerRadius: Radius.xs))
    }
}

#Preview {
    EarTagChip(earTag: "MX-104")
}
