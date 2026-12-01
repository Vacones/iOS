//
//  ListRows.swift
//  Vacones-AI
//
//  Created by Ximena Perez Escalante on 23/11/26.
//

import SwiftUI

/// Fila de un rancho en "Mis ranchos".
struct RanchRow: View {
    private typealias CT = ColorTokens

    var name: String
    var detail: String
    var role: String?

    var body: some View {
        HStack(spacing: Spacing.md) {
            IconBadge(systemName: "building.2.fill", size: 44, cornerRadius: Radius.lg)
            VStack(alignment: .leading, spacing: Spacing.xxs) {
                Text(name)
                    .font(Typography.title3)
                    .foregroundStyle(CT.textHeading)
                Text(detail)
                    .font(Typography.label)
                    .fontWeight(.regular)
                    .foregroundStyle(CT.textSecondary)
            }
            Spacer(minLength: Spacing.sm)
            if let role {
                PillLabel(text: role, foreground: CT.textBrandStrong, font: Typography.caption)
            }
            Image(systemName: "chevron.right")
                .font(.system(size: 13, weight: .semibold))
                .foregroundStyle(CT.textMuted)
        }
        .cardStyle()
    }
}

/// Fila de un miembro del rancho.
struct MemberRow: View {
    private typealias CT = ColorTokens

    var name: String
    var email: String
    var role: String
    var isActive: Bool

    var body: some View {
        HStack(spacing: Spacing.md) {
            InitialsAvatar(name: name, size: 44)
            VStack(alignment: .leading, spacing: Spacing.xxs) {
                Text(name)
                    .font(Typography.title3)
                    .foregroundStyle(CT.textHeading)
                Text(email)
                    .font(Typography.label)
                    .fontWeight(.regular)
                    .foregroundStyle(CT.textSecondary)
                    .lineLimit(1)
            }
            Spacer(minLength: Spacing.sm)
            VStack(alignment: .trailing, spacing: Spacing.xs) {
                PillLabel(text: role, foreground: CT.textBrandStrong, font: Typography.caption)
                if !isActive {
                    StatusTag(text: "Pendiente", status: StatusLevel.warning.rawValue)
                }
            }
        }
        .cardStyle()
    }
}

/// Fila de un corral con el número de vacas.
struct CorralRow: View {
    private typealias CT = ColorTokens

    var name: String
    var cowCount: Int?

    var body: some View {
        HStack(spacing: Spacing.md) {
            IconBadge(systemName: "square.grid.2x2.fill", size: 44, cornerRadius: Radius.lg)
            VStack(alignment: .leading, spacing: Spacing.xxs) {
                Text(name)
                    .font(Typography.title3)
                    .foregroundStyle(CT.textHeading)
                if let cowCount {
                    Text(cowCount == 1 ? "1 vaca activa" : "\(cowCount) vacas activas")
                        .font(Typography.label)
                        .fontWeight(.regular)
                        .foregroundStyle(CT.textSecondary)
                }
            }
            Spacer()
            Image(systemName: "ellipsis")
                .foregroundStyle(CT.textMuted)
        }
        .cardStyle()
    }
}

/// Fila de una lactancia: fecha de parto, fin y días en leche.
struct LactationRow: View {
    private typealias CT = ColorTokens

    var number: Int
    var calvingText: String
    var endText: String?
    var daysText: String
    var onEnd: (() -> Void)? = nil

    var body: some View {
        VStack(alignment: .leading, spacing: Spacing.md) {
            HStack {
                Text("Lactancia \(number)")
                    .font(Typography.title3)
                    .foregroundStyle(CT.textHeading)
                Spacer()
                if endText == nil {
                    StatusTag(text: "Abierta", status: 0)
                } else {
                    StatusTag(text: "Cerrada", status: StatusLevel.neutral.rawValue)
                }
            }
            HStack(spacing: Spacing.sm) {
                InfoTile(systemImage: "calendar", label: "Parto", value: calvingText)
                InfoTile(systemImage: "drop.fill", label: endText == nil ? "Días en leche" : "Fin",
                         value: endText ?? daysText)
            }
            if let onEnd, endText == nil {
                Button("Cerrar lactancia", action: onEnd)
                    .buttonStyle(.vaconesSecondary)
            }
        }
        .cardStyle(padding: 17)
    }
}
