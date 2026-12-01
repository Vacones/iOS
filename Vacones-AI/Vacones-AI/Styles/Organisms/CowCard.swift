//
//  CowCard.swift
//  Vacones-AI
//
//  Created by Ximena Perez Escalante on 23/11/26.
//

import SwiftUI

/// Tarjeta grande de "Mi Ganado": foto, nombre, arete, corral, BCS y tendencia.
struct CowCard: View {
    private typealias CT = ColorTokens

    var cow: Cow
    var corralName: String?
    var latestBCS: Double?
    var lastAssessedText: String?
    var delta: Double?
    /// Rancho de la vaca, para descargar su foto.
    var ranchId: String? = nil

    private var level: BCSLevel? { latestBCS.map(BCSLevel.init(bcs:)) }

    private var borderColor: Color {
        guard let level, level != .optimal else { return ColorPrimitives.gray200 }
        return level.status.border
    }

    private var shortTag: String {
        "#" + (cow.earTag.split(separator: "-").last.map(String.init) ?? cow.earTag)
    }

    var body: some View {
        VStack(alignment: .leading, spacing: Spacing.md) {
            HStack(alignment: .top, spacing: 14) {
                CowAvatar(size: 80, tagOverlay: shortTag, ranchId: ranchId ?? cow.ranchId, cowId: cow.id)
                VStack(alignment: .leading, spacing: 6) {
                    HStack(alignment: .top) {
                        VStack(alignment: .leading, spacing: Spacing.xxs) {
                            Text(cow.displayName)
                                .font(Typography.title2)
                                .foregroundStyle(CT.textHeading)
                                .lineLimit(1)
                            HStack(spacing: 6) {
                                EarTagChip(earTag: cow.earTag)
                                if let breed = cow.breed, !breed.isEmpty {
                                    Text("•").font(Typography.caption).foregroundStyle(CT.textMuted)
                                    Text(breed)
                                        .font(Typography.bodySmall)
                                        .foregroundStyle(CT.textSecondary)
                                        .lineLimit(1)
                                }
                            }
                        }
                        Spacer(minLength: Spacing.xs)
                        if let latestBCS {
                            BCSBadge(bcs: latestBCS)
                        }
                    }
                    Text([corralName ?? "Sin corral", cow.status == .archived ? "Archivada" : nil]
                        .compactMap { $0 }.joined(separator: " • "))
                        .font(Typography.bodySmall)
                        .foregroundStyle(CT.textSecondary)
                }
            }
            Divider().overlay(ColorPrimitives.gray200)
            HStack {
                Label(lastAssessedText ?? "Sin evaluaciones", systemImage: "clock.arrow.circlepath")
                    .font(Typography.caption)
                    .foregroundStyle(CT.textSecondary)
                Spacer()
                if latestBCS != nil {
                    TrendPill(delta: delta)
                }
            }
        }
        .cardStyle(padding: 17, cornerRadius: Radius.xl, border: borderColor)
    }
}
