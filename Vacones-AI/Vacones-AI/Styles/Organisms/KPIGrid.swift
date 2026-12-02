//
//  KPIGrid.swift
//  Vacones-AI
//
//  Created by Ximena Perez Escalante on 23/11/26.
//

import SwiftUI

/// Las 4 métricas clave del panel en una cuadrícula de 2 x 2.
struct KPIGrid: View {
    private typealias CT = ColorTokens

    var dashboard: RanchDashboard

    private var columns: [GridItem] {[GridItem(.flexible(), spacing: Spacing.md), GridItem(.flexible(), spacing: Spacing.md)] }

    var body: some View {
        LazyVGrid(columns: columns, spacing: Spacing.md) {
            KPITile(title: "Total Ganado", systemImage: "pawprint.fill", value: "\(dashboard.activeCows)") {
                PillLabel(text: "\(dashboard.corrals) corrales", foreground: CT.successStrong,
                          background: CT.focusRing.opacity(0.4), font: Typography.micro)
            }
            KPITile(title: "Análisis", systemImage: "viewfinder", value: "\(dashboard.completedAnalyses)") {
                Text("Evaluaciones IA")
                    .font(Typography.captionRegular)
                    .fontWeight(.medium)
                    .foregroundStyle(CT.textSecondary)
            }
            averageTile
            KPITile(title: "Atención", systemImage: "exclamationmark.triangle.fill",
                    value: "\(dashboard.lowBcsAssessments)", suffix: "evaluaciones",
                    isAlert: dashboard.lowBcsAssessments > 0) {
                Text("BCS ≤ \(BCSLevel.lowThreshold, specifier: "%.2f")")
                    .font(Typography.micro)
                    .fontWeight(.regular)
                    .foregroundStyle(CT.textSecondary)
            }
        }
    }

    @ViewBuilder private var averageTile: some View {
        if let average = dashboard.averageSavedBcs {
            let level = BCSLevel(bcs: average)
            KPITile(title: "Promedio BCS", systemImage: "chart.line.uptrend.xyaxis",
                    value: String(format: "%.2f", average), suffix: "/ 5.0") {
                StatusTag(text: level.label, status: level.status.rawValue)
            }
        } else {
            KPITile(title: "Promedio BCS", systemImage: "chart.line.uptrend.xyaxis", value: "—") {
                Text("Sin evaluaciones")
                    .font(Typography.micro)
                    .foregroundStyle(CT.textMuted)
            }
        }
    }
}
