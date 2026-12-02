//
//  ProfileCard.swift
//  Vacones-AI
//
//  Created by Ximena Perez Escalante on 23/11/26.
//

import SwiftUI

/// Tarjeta del perfil: avatar, nombre, correo, rol y rancho activo.
struct ProfileCard: View {
    private typealias CT = ColorTokens

    var name: String
    var email: String
    var role: String?
    var ranchName: String
    var timezone: String?

    var body: some View {
        VStack(alignment: .leading, spacing: Spacing.lg) {
            HStack(alignment: .top, spacing: Spacing.lg) {
                InitialsAvatar(name: name, size: 64)
                    .overlay(alignment: .bottomTrailing) {
                        Circle().fill(CT.focusRing)
                            .frame(width: 14, height: 14)
                            .overlay(Circle().stroke(.white, lineWidth: 2))
                    }
                VStack(alignment: .leading, spacing: Spacing.xs) {
                    Text(name)
                        .font(.system(size: 20, weight: .bold))
                        .foregroundStyle(CT.textHeading)
                    Text(email)
                        .font(Typography.labelBold)
                        .foregroundStyle(CT.textBrandStrong)
                    if let role {
                        StatusTag(text: role, status: 0)
                    }
                }
            }
            Divider().overlay(CT.borderSubtle)
            HStack {
                Label(ranchName, systemImage: "building.2")
                    .font(Typography.body)
                    .foregroundStyle(CT.textSecondary)
                Spacer()
                if let timezone {
                    PillLabel(text: timezone, foreground: CT.textHeading, font: Typography.caption)
                }
            }
        }
        .cardStyle(padding: 17)
        .overlay(alignment: .top) {
            UnevenRoundedRectangle(topLeadingRadius: Radius.lg, topTrailingRadius: Radius.lg)
                .fill(CT.actionPrimary)
                .frame(height: 6)
        }
    }
}

#Preview {
    ProfileCard(name: "Carlos Mendoza", email: "carlos@caetec.mx", role: "Dueño",
                ranchName: "CAETEC", timezone: "America/Mexico_City")
        .padding()
}
