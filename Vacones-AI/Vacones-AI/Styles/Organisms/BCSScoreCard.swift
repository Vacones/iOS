//
//  BCSScoreCard.swift
//  Vacones-AI
//
//  Created by Ximena Perez Escalante on 23/11/26.
//

import SwiftUI

/// "Condición Corporal Actual": puntaje grande, estado, barra de escala y dato extra.
struct BCSScoreCard: View {
    private typealias CT = ColorTokens

    var bcs: Double
    var title: String = "Condición Corporal Actual"
    var dateText: String? = nil
    var footer: String? = nil

    private var level: BCSLevel { BCSLevel(bcs: bcs) }

    var body: some View {
        VStack(alignment: .leading, spacing: Spacing.lg) {
            HStack(alignment: .top) {
                Label(title, systemImage: "waveform.path.ecg")
                    .font(.system(size: 18, weight: .semibold))
                    .foregroundStyle(CT.textHeading)
                Spacer(minLength: Spacing.sm)
                if let dateText {
                    Text(dateText)
                        .font(Typography.caption)
                        .foregroundStyle(CT.textSecondary)
                        .multilineTextAlignment(.trailing)
                }
            }
            .padding(.bottom, Spacing.sm)
            .overlay(alignment: .bottom) { Rectangle().fill(CT.borderSubtle).frame(height: 1) }

            HStack(alignment: .bottom) {
                VStack(alignment: .leading, spacing: Spacing.xxs) {
                    Text("Puntaje BCS (escala 1-5)")
                        .font(Typography.caption)
                        .textCase(.uppercase)
                        .foregroundStyle(CT.textSecondary)
                    BCSValueLabel(bcs: bcs, style: .hero)
                }
                Spacer()
                StatusTag(text: level.label, status: level.status.rawValue)
                    .scaleEffect(1.15, anchor: .trailing)
            }

            VStack(spacing: 6) {
                HStack(alignment: .top) {
                    Text("Delgada\n(1.0)")
                    Spacer()
                    Text("Rango óptimo\n(\(BCSLevel.optimalRange.lowerBound, specifier: "%.1f") - \(BCSLevel.optimalRange.upperBound, specifier: "%.1f"))")
                        .foregroundStyle(CT.textBrandStrong)
                        .multilineTextAlignment(.center)
                    Spacer()
                    Text("Sobrepeso\n(5.0)")
                        .multilineTextAlignment(.trailing)
                }
                .font(Typography.caption)
                .foregroundStyle(CT.textSecondary)
                RangeBar(value: bcs)
            }

            if let footer {
                Text(footer)
                    .font(Typography.caption)
                    .foregroundStyle(CT.textSecondary)
                    .padding(.top, Spacing.sm)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .overlay(alignment: .top) { Rectangle().fill(CT.borderSubtle).frame(height: 1) }
            }
        }
        .cardStyle(padding: 17, border: ColorPrimitives.gray200)
    }
}

#Preview {
    BCSScoreCard(bcs: 3.25, dateText: "Último análisis:\n14 oct", footer: "Modelo resnet-yolo v4.2")
        .padding()
}
