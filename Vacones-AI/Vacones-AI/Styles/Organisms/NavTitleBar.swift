//
//  NavTitleBar.swift
//  Vacones-AI
//
//  Created by Ximena Perez Escalante on 23/11/26.
//

import SwiftUI

/// Barra de navegación de las pantallas de detalle: flecha de regreso del sistema,
/// título con subtítulo y punto verde
struct NavTitleBar: ViewModifier {
    private typealias CT = ColorTokens

    var title: String
    var subtitle: String?

    func body(content: Content) -> some View {
        content
            .navigationTitle(title)
            .navigationBarTitleDisplayMode(.inline)
            .toolbarBackground(CT.surface, for: .navigationBar)
            .toolbarBackground(.visible, for: .navigationBar)
            .toolbar {
                ToolbarItem(placement: .principal) {
                    VStack(alignment: .leading, spacing: 0) {
                        Text(title)
                            .font(Typography.title2)
                            .tracking(-0.45)
                            .foregroundStyle(CT.textHeading)
                            .lineLimit(1)
                        if let subtitle {
                            HStack(spacing: Spacing.xs) {
                                StatusCircle(color: 0)
                                Text(subtitle)
                                    .font(Typography.caption)
                                    .foregroundStyle(CT.textSecondary)
                                    .lineLimit(1)
                            }
                        }
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                }
            }
    }
}

extension View {
    func navTitleBar(_ title: String, subtitle: String? = nil) -> some View {
        modifier(NavTitleBar(title: title, subtitle: subtitle))
    }
}
