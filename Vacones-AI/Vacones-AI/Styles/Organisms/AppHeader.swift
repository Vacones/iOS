//
//  AppHeader.swift
//  Vacones-AI
//
//  Created by Ximena Perez Escalante on 23/11/26.
//

import SwiftUI

/// Barra superior de las pantallas principales: logo, nombre del rancho y acción a la derecha.
struct AppHeader<Trailing: View>: View {
    private typealias CT = ColorTokens

    var title: String
    var subtitle: String? = nil
    @ViewBuilder var trailing: () -> Trailing

    var body: some View {
        HStack(spacing: 10) {
            VaconesLogo(size: 40, cornerRadius: Radius.lg)
            VStack(alignment: .leading, spacing: 0) {
                Text(title)
                    .font(Typography.title3)
                    .tracking(-0.4)
                    .foregroundStyle(CT.textHeading)
                    .lineLimit(1)
                if let subtitle {
                    Text(subtitle)
                        .font(Typography.captionRegular)
                        .fontWeight(.medium)
                        .foregroundStyle(CT.textSecondary)
                        .lineLimit(1)
                }
            }
            Spacer(minLength: Spacing.sm)
            trailing()
        }
        .padding(.horizontal, Spacing.screen)
        .frame(height: 64)
        .background(CT.surface)
        .overlay(alignment: .bottom) {
            Rectangle().fill(CT.borderSubtle).frame(height: 1)
        }
    }
}

extension AppHeader where Trailing == EmptyView {
    init(title: String, subtitle: String? = nil) {
        self.init(title: title, subtitle: subtitle) { EmptyView() }
    }
}

#Preview {
    AppHeader(title: "VACONES AI", subtitle: "CAETEC") {
        InitialsAvatar(name: "Carlos Mendoza")
    }
}
