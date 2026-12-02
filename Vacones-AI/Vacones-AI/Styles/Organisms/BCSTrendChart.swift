//
//  BCSTrendChart.swift
//  Vacones-AI
//
//  Created by Ximena Perez Escalante on 23/11/26.
//

import SwiftUI
import Charts

/// "Evolución BCS en el Tiempo" con la zona óptima sombreada.
struct BCSTrendChart: View {
    private typealias CT = ColorTokens

    struct Point: Identifiable {
        let date: Date
        let bcs: Double
        var id: Date { date }
    }

    var points: [Point]
    var delta: Double?

    private var yDomain: ClosedRange<Double> {
        let values = points.map(\.bcs)
        let low = min(values.min() ?? 2.5, BCSLevel.optimalRange.lowerBound - 0.5)
        let high = max(values.max() ?? 3.5, BCSLevel.optimalRange.upperBound + 0.25)
        return max(1, low)...min(5, high)
    }

    var body: some View {
        VStack(alignment: .leading, spacing: Spacing.sm) {
            HStack {
                VStack(alignment: .leading, spacing: 0) {
                    Text("Evolución BCS en el Tiempo")
                        .font(.system(size: 18, weight: .semibold))
                        .foregroundStyle(CT.textHeading)
                    Text("\(points.count) evaluaciones guardadas")
                        .font(Typography.caption)
                        .foregroundStyle(CT.textSecondary)
                }
                Spacer()
                Image(systemName: "chart.line.uptrend.xyaxis")
                    .foregroundStyle(CT.textSecondary)
            }

            if let delta, abs(delta) >= 0.01 {
                Label(delta > 0
                      ? String(format: "+%.2f desde la evaluación anterior: evolución positiva.", delta)
                      : String(format: "%.2f desde la evaluación anterior: revisar ración.", delta),
                      systemImage: delta > 0 ? "chart.line.uptrend.xyaxis" : "chart.line.downtrend.xyaxis")
                    .font(Typography.caption)
                    .foregroundStyle(delta > 0 ? CT.successStrong : CT.warningForeground)
                    .padding(11)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background((delta > 0 ? CT.focusRing.opacity(0.2) : CT.warningBackground),
                                in: RoundedRectangle(cornerRadius: Radius.md))
            }

            Chart {
                RectangleMark(yStart: .value("Mín", BCSLevel.optimalRange.lowerBound),
                              yEnd: .value("Máx", BCSLevel.optimalRange.upperBound))
                    .foregroundStyle(CT.focusRing.opacity(0.18))
                    .annotation(position: .overlay, alignment: .topTrailing) {
                        Text("Zona óptima")
                            .font(.system(size: 9, weight: .bold))
                            .foregroundStyle(CT.successStrong)
                            .padding(Spacing.xxs)
                    }
                ForEach(points) { point in
                    LineMark(x: .value("Fecha", point.date), y: .value("BCS", point.bcs))
                        .foregroundStyle(CT.textBrandStrong)
                        .interpolationMethod(.monotone)
                    PointMark(x: .value("Fecha", point.date), y: .value("BCS", point.bcs))
                        .foregroundStyle(point.id == points.last?.id ? CT.successSolid : CT.textBrandStrong)
                        .annotation(position: .bottom) {
                            Text(point.bcs, format: .number.precision(.fractionLength(1)))
                                .font(.system(size: 9, weight: .bold))
                                .foregroundStyle(CT.textSecondary)
                        }
                }
            }
            .chartYScale(domain: yDomain)
            .chartXAxis {
                AxisMarks(values: .automatic(desiredCount: 5)) { _ in
                    AxisValueLabel(format: .dateTime.month(.abbreviated))
                }
            }
            .frame(height: 176)
        }
        .cardStyle(padding: 17, border: ColorPrimitives.gray200)
    }
}
