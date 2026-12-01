//
//  HomeCards.swift
//  Vacones-AI
//
//  Created by Ximena Perez Escalante on 01/12/26.
//

import SwiftUI

/// "PANEL VETERINARIO / Hola, Carlos / resumen".
struct WelcomeCard: View {
    private typealias CT = ColorTokens

    var firstName: String
    var analysisCount: Int

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            Text("PANEL VETERINARIO")
                .font(.system(size: 10, weight: .bold))
                .tracking(1)
                .foregroundStyle(CT.textBrandStrong)
            Text("Hola, \(firstName)")
                .font(.system(size: 21, weight: .bold))
                .foregroundStyle(CT.textHeading)
                .padding(.top, 7)
            Text("El rancho está listo para inspección. \(analysisCount) análisis completados registrados.")
                .font(.system(size: 12))
                .foregroundStyle(CT.textMuted)
                .lineSpacing(3)
                .padding(.top, 4)
        }
        .cardStyle(padding: 16)
    }
}

/// Métrica del Inicio: etiqueta e ícono arriba, valor grande y pie (`MetricCard` de Android).
struct MetricCard: View {
    private typealias CT = ColorTokens

    var label: String
    var value: String
    var caption: String
    var systemImage: String
    var attention = false

    private var accent: Color { attention ? Color(hex: 0xB04744) : CT.actionPrimary }

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack {
                Text(label)
                    .font(.system(size: 11, weight: .medium))
                    .foregroundStyle(CT.textHeading)
                    .lineLimit(1)
                Spacer(minLength: 4)
                PageIcon(name: systemImage, size: 18)
                    .foregroundStyle(accent)
            }
            Spacer(minLength: 0)
            Text(value)
                .font(.system(size: 25, weight: .bold))
                .foregroundStyle(accent)
            Text(caption)
                .font(.system(size: 10))
                .foregroundStyle(CT.textMuted)
                .lineLimit(2)
        }
        .padding(12)
        .frame(maxWidth: .infinity, alignment: .leading)
        .frame(height: 123)
        .background(CT.surface, in: RoundedRectangle(cornerRadius: 13))
        .overlay(RoundedRectangle(cornerRadius: 13).strokeBorder(CT.borderDefault, lineWidth: 1))
    }
}

/// "Primeros pasos": corral, vaca y primer análisis con barra de avance (`FirstStepsCard`).
struct FirstStepsCard: View {
    private typealias CT = ColorTokens

    var dashboard: RanchDashboard
    var canEdit: Bool
    var onCreateCorral: () -> Void
    var onRegisterCow: () -> Void
    var onAnalyze: () -> Void

    private var steps: [(title: String, subtitle: String, done: Bool, action: () -> Void)] {
        [("Crea un corral", "Para ubicar a cada vaca dentro del rancho.", dashboard.corrals > 0, onCreateCorral),
         ("Registra una vaca", "Con su número de arete.", dashboard.activeCows > 0, onRegisterCow),
         ("Analiza una vaca", "Toma tres fotos traseras y guarda el resultado.", dashboard.completedAnalyses > 0, onAnalyze)]
    }

    var body: some View {
        let done = steps.filter(\.done).count
        VStack(alignment: .leading, spacing: 0) {
            HStack {
                Text("Primeros pasos")
                    .font(.system(size: 17, weight: .bold))
                    .foregroundStyle(CT.textHeading)
                Spacer()
                Text("\(done) de 3")
                    .font(.system(size: 12, weight: .bold))
                    .foregroundStyle(CT.actionPrimary)
            }
            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    Capsule().fill(CT.surfaceBrand)
                    Capsule().fill(CT.actionPrimary).frame(width: geo.size.width * CGFloat(done) / 3)
                }
            }
            .frame(height: 6)
            .padding(.top, 8)
            .padding(.bottom, 6)
            ForEach(Array(steps.enumerated()), id: \.offset) { index, step in
                let enabled = !step.done && canEdit
                Button(action: step.action) {
                    HStack(spacing: 12) {
                        ZStack {
                            Circle().fill(step.done ? CT.actionPrimary : CT.surfaceBrand)
                            if step.done {
                                Image(systemName: "checkmark")
                                    .font(.system(size: 12, weight: .bold))
                                    .foregroundStyle(.white)
                            } else {
                                Text("\(index + 1)")
                                    .font(.system(size: 12, weight: .bold))
                                    .foregroundStyle(CT.actionPrimary)
                            }
                        }
                        .frame(width: 26, height: 26)
                        VStack(alignment: .leading, spacing: 1) {
                            Text(step.title)
                                .font(.system(size: 14, weight: .semibold))
                                .foregroundStyle(step.done ? CT.textMuted : CT.textHeading)
                                .strikethrough(step.done)
                            Text(step.subtitle)
                                .font(.system(size: 11))
                                .foregroundStyle(CT.textMuted)
                        }
                        Spacer(minLength: 0)
                        if enabled {
                            Image(systemName: "chevron.right")
                                .font(.system(size: 13, weight: .semibold))
                                .foregroundStyle(CT.actionPrimary)
                        }
                    }
                    .padding(.vertical, 10)
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .disabled(!enabled)
            }
        }
        .cardStyle(padding: 16, cornerRadius: 16)
    }
}

/// Análisis reciente del Inicio: foto, vaca, corral y tiempo, BCS y estado
/// (`RecentActivityCard` de Android). Con BCS ≤ 2.75 lleva la franja roja.
struct RecentActivityCard: View {
    private typealias CT = ColorTokens

    var cow: Cow
    var bcs: Double?
    var date: Date?
    var ranchId: String?

    private var attention: Bool { bcs.map(BCSLevel.isLow) ?? false }

    var body: some View {
        HStack(spacing: 0) {
            CowPhotoBox(ranchId: ranchId, cowId: cow.id, size: 59, cornerRadius: 10, iconSize: 38)
                .padding(.leading, 13)
            VStack(alignment: .leading, spacing: 2) {
                HStack(spacing: 0) {
                    Text(cow.displayName)
                        .font(.system(size: 15, weight: .bold))
                        .foregroundStyle(CT.textHeading)
                        .lineLimit(1)
                    Text(" #\(cow.earTag)")
                        .font(.system(size: 10, weight: .bold))
                        .foregroundStyle(CT.textMuted)
                        .lineLimit(1)
                }
                Text("\(cow.corralName ?? "Sin corral") • \(DisplayFormat.relativeShort(date))")
                    .font(.system(size: 11))
                    .foregroundStyle(CT.textSecondary)
                    .lineLimit(1)
            }
            .padding(.leading, 11)
            Spacer(minLength: 4)
            VStack(alignment: .trailing, spacing: 3) {
                HStack(alignment: .lastTextBaseline, spacing: 0) {
                    Text(bcs.map(DisplayFormat.bcs) ?? "—")
                        .font(.system(size: 24, weight: .bold))
                        .foregroundStyle(attention ? Color(hex: 0xBD2727) : CT.textHeading)
                    Text(" BCS")
                        .font(.system(size: 10))
                        .foregroundStyle(CT.textMuted)
                }
                StatusPill(text: attention ? "Atención" : "En rango", tone: attention ? .alert : .ok)
            }
            .padding(.trailing, 12)
        }
        .frame(height: 91)
        .background(CT.surface)
        .overlay(alignment: .leading) {
            if attention { Rectangle().fill(Color(hex: 0xBF2020)).frame(width: 4) }
        }
        .clipShape(RoundedRectangle(cornerRadius: 14))
        .overlay(RoundedRectangle(cornerRadius: 14)
            .strokeBorder(attention ? Color(hex: 0xEEB5B5) : CT.borderDefault, lineWidth: 1))
    }
}
