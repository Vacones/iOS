//
//  SectionHeader.swift
//  Vacones-AI
//
//  Created by Ximena Perez Escalante on 23/11/26.
//

import SwiftUI

/// Título de sección con contenido opcional a la derecha ("Últimos análisis  Hoy   Corrales").
struct SectionHeader<Trailing: View>: View {
    private typealias CT = ColorTokens

    var title: String
    var systemImage: String? = nil
    @ViewBuilder var trailing: () -> Trailing

    var body: some View {
        HStack(spacing: 6) {
            if let systemImage {
                Image(systemName: systemImage)
                    .font(Typography.labelBold)
                    .foregroundStyle(CT.textSecondary)
            }
            Text(title)
                .font(systemImage == nil ? Typography.title2 : Typography.labelBold)
                .foregroundStyle(systemImage == nil ? CT.textHeading : CT.textSecondary)
                .textCase(systemImage == nil ? nil : .uppercase)
            Spacer(minLength: Spacing.sm)
            trailing()
        }
        .padding(.horizontal, Spacing.xxs)
    }
}

extension SectionHeader where Trailing == EmptyView {
    init(title: String, systemImage: String? = nil) {
        self.init(title: title, systemImage: systemImage) { EmptyView() }
    }
}

#Preview {
    VStack {
        SectionHeader(title: "Últimos análisis") { PillLabel(text: "Hoy") }
        SectionHeader(title: "Ayer • 23 octubre 2024", systemImage: "calendar") {
            Text("1 registro").font(Typography.caption).foregroundStyle(.secondary)
        }
    }
    .padding()
}
