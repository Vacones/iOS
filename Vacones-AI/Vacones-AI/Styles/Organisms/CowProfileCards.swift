//
//  CowProfileCards.swift
//  Vacones-AI
//
//  Created by Ximena Perez Escalante on 01/12/26.
//

import SwiftUI
import Charts

private let profileBorder = Color(hex: 0xCCD8C9)
private let paleBlue = Color(hex: 0xEEF3FF)

/// Encabezado de la ficha: foto grande con estado y arete, y los datos de la vaca
struct CowProfileHeroCard: View {
    private typealias CT = ColorTokens

    var cow: Cow
    var ranchId: String?
    var ageText: String?
    var daysInMilk: Int?
    var corralName: String?

    var body: some View {
        VStack(spacing: 0) {
            CowPhotoBox(ranchId: ranchId, cowId: cow.id, height: 216, cornerRadius: 0, iconSize: 140,
                        iconTint: Color(hex: 0x658F69),
                        gradient: [Color(hex: 0xECF5ED), Color(hex: 0xB9D9BE), Color(hex: 0x2C4F36)])
                .overlay(alignment: .topLeading) {
                    Text("● \(cow.status == .archived ? "Archivada" : "Activa")")
                        .font(.system(size: 10, weight: .bold))
                        .foregroundStyle(CT.actionPrimary)
                        .padding(.horizontal, 9)
                        .padding(.vertical, 6)
                        .background(.white.opacity(0.94), in: Capsule())
                        .padding(12)
                }
                .overlay(alignment: .topTrailing) {
                    Text("#\(cow.earTag)")
                        .font(.system(size: 10, weight: .bold))
                        .foregroundStyle(.white)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 6)
                        .background(CT.textHeading.opacity(0.78), in: RoundedRectangle(cornerRadius: 8))
                        .padding(12)
                }
                .overlay(alignment: .bottomLeading) {
                    VStack(alignment: .leading, spacing: 0) {
                        Text("ARETE OFICIAL")
                            .font(.system(size: 9, weight: .bold))
                            .foregroundStyle(.white.opacity(0.88))
                        Text(cow.displayName)
                            .font(.system(size: 22, weight: .bold))
                            .foregroundStyle(.white)
                    }
                    .padding(13)
                }

            VStack(spacing: 8) {
                HStack(spacing: 8) {
                    tile("✿ Raza", cow.breed ?? Cow.defaultBreed)
                    tile("▦ Edad", ageText ?? "Sin dato")
                }
                HStack(spacing: 8) {
                    tile("⚖ Peso actual", cow.weightKg.map { "\(DisplayFormat.number($0)) kg" } ?? "Sin dato")
                    tile("◉ Días en leche (DEL)", daysInMilk.map { "\($0) días" } ?? "Sin dato")
                }
                HStack {
                    Text("▦  Asignación")
                        .font(.system(size: 10, weight: .semibold))
                        .foregroundStyle(Color(hex: 0x465146))
                    Spacer()
                    Text(corralName ?? "Sin corral")
                        .font(.system(size: 12, weight: .bold))
                        .foregroundStyle(CT.textHeading)
                }
                .padding(.horizontal, 12)
                .padding(.vertical, 11)
                .background(paleBlue, in: RoundedRectangle(cornerRadius: 8))
                .overlay(RoundedRectangle(cornerRadius: 8).strokeBorder(profileBorder, lineWidth: 1))
            }
            .padding(.horizontal, 14)
            .padding(.top, 13)
            .padding(.bottom, 14)
        }
        .background(CT.surface)
        .clipShape(RoundedRectangle(cornerRadius: 13))
        .overlay(RoundedRectangle(cornerRadius: 13).strokeBorder(profileBorder, lineWidth: 1))
    }

    private func tile(_ label: String, _ value: String) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            Text(label)
                .font(.system(size: 10, weight: .semibold))
                .foregroundStyle(Color(hex: 0x455248))
                .lineLimit(2)
            Spacer(minLength: 0)
            Text(value)
                .font(.system(size: value == "Sin dato" ? 13 : 15, weight: .bold))
                .foregroundStyle(CT.textHeading)
                .lineLimit(2)
        }
        .padding(.horizontal, 10)
        .padding(.vertical, 9)
        .frame(maxWidth: .infinity, alignment: .leading)
        .frame(height: 74)
        .background(paleBlue, in: RoundedRectangle(cornerRadius: 8))
        .overlay(RoundedRectangle(cornerRadius: 8).strokeBorder(profileBorder, lineWidth: 1))
    }
}

/// "Condición Corporal Actual"
struct CurrentBCSCard: View {
    private typealias CT = ColorTokens

    /// De la más reciente a la más antigua.
    var records: [BCSAssessment]

    var body: some View {
        let latest = records.first
        let review = latest.map { Cow.needsReview($0.bcs) } ?? false
        VStack(alignment: .leading, spacing: 0) {
            HStack(spacing: 6) {
                Image(systemName: "chart.xyaxis.line")
                    .font(.system(size: 16))
                    .foregroundStyle(CT.actionPrimary)
                Text("Condición Corporal Actual")
                    .font(.system(size: 16, weight: .bold))
                    .foregroundStyle(CT.textHeading)
                Spacer(minLength: 4)
                Text(latest.flatMap { DisplayFormat.dayMonth($0.date) }.map { "Último análisis: \($0)" } ?? "Sin análisis")
                    .font(.system(size: 9, weight: .semibold))
                    .foregroundStyle(Color(hex: 0x4B554B))
            }
            divider.padding(.vertical, 11)
            Text("PUNTAJE BCS (ESCALA 1–5)")
                .font(.system(size: 10, weight: .bold))
                .foregroundStyle(Color(hex: 0x4E5B50))
            HStack(alignment: .lastTextBaseline, spacing: 0) {
                Text(latest.map { DisplayFormat.bcs($0.bcs) } ?? "—")
                    .font(.system(size: 36, weight: .bold))
                    .foregroundStyle(CT.actionPrimary)
                Text(" / 5.0")
                    .font(.system(size: 16))
                    .foregroundStyle(Color(hex: 0x455046))
                Spacer()
                if latest != nil {
                    StatusPill(text: review ? "Revisar" : "En rango", tone: review ? .review : .ok)
                }
            }
            HStack(alignment: .top) {
                Text("Delgada\n(1.0)")
                    .foregroundStyle(Color(hex: 0x4D584F))
                Spacer()
                Text("Rango de referencia\n(3.0–3.5)")
                    .fontWeight(.bold)
                    .foregroundStyle(CT.actionPrimary)
                Spacer()
                Text("BCS alto\n(5.0)")
                    .foregroundStyle(Color(hex: 0x4D584F))
            }
            .font(.system(size: 9))
            .padding(.top, 14)
            BCSRangeBar(score: latest?.bcs)
                .padding(.top, 5)
            divider.padding(.vertical, 12)
            HStack {
                stat("Evaluaciones", "\(records.count)")
                stat("Cambio reciente", delta.map { ($0 > 0 ? "+" : "") + DisplayFormat.bcs($0) } ?? "—")
            }
        }
        .padding(15)
        .background(CT.surface, in: RoundedRectangle(cornerRadius: 13))
        .overlay(RoundedRectangle(cornerRadius: 13).strokeBorder(profileBorder, lineWidth: 1))
    }

    private var delta: Double? { records.count > 1 ? records[0].bcs - records[1].bcs : nil }

    private var divider: some View { Rectangle().fill(Color(hex: 0xDCE4DD)).frame(height: 1) }

    private func stat(_ label: String, _ value: String) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            Text(label).font(.system(size: 10)).foregroundStyle(CT.textMuted)
            Text(value).font(.system(size: 17, weight: .bold)).foregroundStyle(CT.textHeading)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

/// Barra 1–5 con la zona de referencia (3.0–3.5) y un punto verde en el BCS.
struct BCSRangeBar: View {
    var score: Double?

    var body: some View {
        GeometryReader { geo in
            let w = geo.size.width
            ZStack(alignment: .leading) {
                RoundedRectangle(cornerRadius: 7).fill(Color(hex: 0xE6EEFF))
                Rectangle().fill(Color(hex: 0xA9F1CE))
                    .frame(width: w * 0.14)
                    .offset(x: w * 0.49)
                if let score {
                    let x = min(max(w * (score - 1) / 4, 5), w - 5)
                    Circle().fill(ColorTokens.actionPrimary)
                        .frame(width: 10, height: 10)
                        .offset(x: x - 5)
                }
            }
        }
        .frame(height: 13)
        .accessibilityElement()
        .accessibilityLabel(score.map { "BCS \(DisplayFormat.bcs($0)) de 5" } ?? "Sin BCS")
    }
}

/// "Evolución BCS en el Tiempo" 
struct BCSTrendCard: View {
    private typealias CT = ColorTokens

    /// De la más reciente a la más antigua.
    var records: [BCSAssessment]

    private let green = Color(hex: 0x007A57)

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack {
                Text("Evolución BCS en el Tiempo")
                    .font(.system(size: 16, weight: .bold))
                    .foregroundStyle(CT.textHeading)
                Spacer()
                Image(systemName: "chart.xyaxis.line")
                    .foregroundStyle(CT.textMuted)
            }
            Text("Trayectoria según evaluaciones guardadas")
                .font(.system(size: 10))
                .foregroundStyle(CT.textMuted)
                .padding(.bottom, 13)
            if records.count < 2 {
                Text("La gráfica aparecerá después de dos evaluaciones.")
                    .font(.system(size: 11))
                    .foregroundStyle(CT.textMuted)
                    .frame(maxWidth: .infinity, minHeight: 135)
                    .background(Color(hex: 0xF3F8F4), in: RoundedRectangle(cornerRadius: 8))
            } else {
                let delta = records[0].bcs - records[1].bcs
                Text(delta > 0 ? "↗  El BCS subió \(DisplayFormat.bcs(delta)) desde el análisis anterior."
                     : delta < 0 ? "↘  El BCS bajó \(DisplayFormat.bcs(-delta)) desde el análisis anterior."
                     : "→  El BCS se mantiene estable.")
                    .font(.system(size: 10, weight: .semibold))
                    .foregroundStyle(Color(hex: 0x007153))
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(10)
                    .background(Color(hex: 0xE7FFF2), in: RoundedRectangle(cornerRadius: 8))
                chart
                    .padding(.top, 16)
            }
        }
        .padding(15)
        .background(CT.surface, in: RoundedRectangle(cornerRadius: 13))
        .overlay(RoundedRectangle(cornerRadius: 13).strokeBorder(profileBorder, lineWidth: 1))
    }

    private var points: [(index: Int, record: BCSAssessment)] {
        Array(records.prefix(6).reversed().enumerated()).map { ($0.offset, $0.element) }
    }

    private var domain: ClosedRange<Double> {
        let values = points.map(\.record.bcs)
        let low = max(1, ((values.min() ?? 2.5) * 2).rounded(.down) / 2 - 0.25)
        let high = max(low + 0.5, min(5, ((values.max() ?? 3.5) * 2).rounded(.up) / 2 + 0.25))
        return low...high
    }

    private var chart: some View {
        let domain = domain
        let mid = (domain.lowerBound + domain.upperBound) / 2
        return Chart {
            ForEach(points, id: \.index) { point in
                LineMark(x: .value("Análisis", point.index), y: .value("BCS", point.record.bcs))
                    .foregroundStyle(green)
                    .lineStyle(StrokeStyle(lineWidth: 2))
                PointMark(x: .value("Análisis", point.index), y: .value("BCS", point.record.bcs))
                    .symbol {
                        Circle().fill(green).frame(width: 6, height: 6)
                            .overlay(Circle().stroke(.white, lineWidth: 2).frame(width: 10, height: 10))
                    }
            }
        }
        .chartYScale(domain: domain)
        .chartXScale(domain: -0.2...Double(max(points.count - 1, 1)) + 0.2)
        .chartYAxis {
            AxisMarks(position: .leading, values: [domain.lowerBound, mid, domain.upperBound]) { value in
                AxisGridLine(stroke: StrokeStyle(lineWidth: 1, dash: [4, 3]))
                    .foregroundStyle(Color(hex: 0xD5E5DD))
                AxisValueLabel {
                    if let v = value.as(Double.self) {
                        Text(String(format: "%.1f", v)).font(.system(size: 10)).foregroundStyle(Color(hex: 0x657369))
                    }
                }
            }
        }
        .chartXAxis {
            AxisMarks(values: points.map(\.index)) { value in
                AxisValueLabel {
                    if let i = value.as(Int.self), let date = points.first(where: { $0.index == i })?.record.date {
                        Text(date.formatted(.dateTime.month(.abbreviated).locale(Locale(identifier: "es_MX"))))
                            .font(.system(size: 10))
                            .foregroundStyle(Color(hex: 0x657369))
                    }
                }
            }
        }
        .frame(height: 175)
    }
}
