//
//  CowListCard.swift
//  Vacones-AI
//
//  Created by Ximena Perez Escalante on 01/12/26.
//

import SwiftUI

/// Tarjeta de Mi Ganado: foto, nombre, arete, estado, corral,
/// el último BCS con su lectura y el cambio respecto al análisis anterior.
struct CowListCard: View {
    private typealias CT = ColorTokens

    var cow: Cow
    var ranchId: String?
    var latest: BCSAssessment?
    var delta: Double?
    var isPending = false
    var didFail = false

    private let warning = Color(hex: 0xB84A1A)
    private let softWarning = Color(hex: 0xFFF5E6)
    private let okGreen = Color(hex: 0x007153)

    private var low: Bool { latest.map { $0.bcs <= BCSLevel.lowThreshold } ?? false }
    private var high: Bool { latest.map { $0.bcs > BCSLevel.modelUpperLimit } ?? false }
    private var review: Bool { low || high }

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack(spacing: 0) {
                CowPhotoBox(ranchId: ranchId, cowId: cow.id, size: 77, cornerRadius: 11, iconSize: 45,
                            showsNoPhotoLabel: true, gradient: [Color(hex: 0xE1F0E8), Color(hex: 0xBFDCC7)])
                VStack(alignment: .leading, spacing: 0) {
                    Text(cow.displayName)
                        .font(.system(size: 16, weight: .bold))
                        .foregroundStyle(CT.textHeading)
                        .lineLimit(1)
                    HStack(spacing: 0) {
                        Text("#\(cow.earTag)")
                            .font(.system(size: 10, weight: .bold))
                            .foregroundStyle(CT.textHeading)
                            .padding(.horizontal, 5)
                            .padding(.vertical, 3)
                            .background(Color(hex: 0xEAF0FA), in: RoundedRectangle(cornerRadius: 5))
                        Text(" · \(cow.status == .archived ? "Archivada" : "Activa")")
                            .font(.system(size: 10))
                            .foregroundStyle(CT.textMuted)
                            .lineLimit(1)
                    }
                    .padding(.top, 2)
                    Text(cow.corralName ?? "Sin corral")
                        .font(.system(size: 11))
                        .foregroundStyle(CT.textSecondary)
                        .lineLimit(1)
                        .padding(.top, 5)
                }
                .padding(.leading, 11)
                .padding(.trailing, 4)
                Spacer(minLength: 0)
                VStack(alignment: .trailing, spacing: 3) {
                    if let latest {
                        StatusPill(text: "BCS \(DisplayFormat.bcs(latest.bcs))", tone: review ? .review : .ok, fontSize: 11)
                        Text(low ? "Delgada · Revisar" : (high ? "BCS alto · Revisar" : "En rango"))
                            .font(.system(size: 9, weight: .semibold))
                            .foregroundStyle(review ? warning : okGreen)
                    } else {
                        Text(isPending ? "Cargando BCS…" : (didFail ? "BCS no disponible" : "Sin BCS"))
                            .font(.system(size: 9))
                            .foregroundStyle(CT.textMuted)
                    }
                }
            }
            Rectangle().fill(Color(hex: 0xDDE3E0)).frame(height: 1)
                .padding(.top, 11)
            HStack(spacing: 3) {
                Image(systemName: "clock.arrow.circlepath")
                    .font(.system(size: 11))
                    .foregroundStyle(CT.textMuted)
                Text(latest.flatMap { DisplayFormat.assessmentDate($0.date) } ?? "Sin análisis guardado")
                    .font(.system(size: 10))
                    .foregroundStyle(Color(hex: 0x525C54))
                    .lineLimit(1)
                Spacer(minLength: 4)
                if let delta {
                    deltaPill(delta)
                }
            }
            .padding(.top, 8)
        }
        .padding(14)
        .background(CT.surface, in: RoundedRectangle(cornerRadius: 16))
        .overlay(RoundedRectangle(cornerRadius: 16)
            .strokeBorder(review ? Color(hex: 0xFFD796) : Color(hex: 0xC9D5D0), lineWidth: 1))
    }

    private func deltaPill(_ delta: Double) -> some View {
        let stable = abs(delta) < 0.01
        let color = delta < -0.01 ? warning : (delta > 0.01 ? okGreen : CT.textMuted)
        let text = stable ? "→ Estable" : (delta > 0 ? "↗ +" : "↘ ") + DisplayFormat.bcs(delta) + " BCS"
        return Text(text)
            .font(.system(size: 10, weight: .semibold))
            .foregroundStyle(color)
            .padding(.horizontal, 6)
            .padding(.vertical, 3)
            .background(delta < -0.01 ? softWarning : Color(hex: 0xE8FFF3), in: RoundedRectangle(cornerRadius: 5))
    }
}
