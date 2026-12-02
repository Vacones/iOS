//
//  RangeBar.swift
//  Vacones-AI
//
//  Created by Ximena Perez Escalante on 23/11/26.
//

import SwiftUI

/// Barra de escala 1 a 5 con la zona óptima sombreada y una aguja en el valor actual.
struct RangeBar: View {
    private typealias CT = ColorTokens

    var value: Double
    var range: ClosedRange<Double> = 1...5
    var optimal: ClosedRange<Double> = BCSLevel.optimalRange
    var height: CGFloat = 12

    private func position(_ v: Double, width: CGFloat) -> CGFloat {
        let clamped = min(max(v, range.lowerBound), range.upperBound)
        return (clamped - range.lowerBound) / (range.upperBound - range.lowerBound) * width
    }

    var body: some View {
        GeometryReader { geo in
            let width = geo.size.width
            ZStack(alignment: .leading) {
                Capsule().fill(CT.surfaceSunken)
                Rectangle()
                    .fill(CT.focusRing.opacity(0.5))
                    .frame(width: position(optimal.upperBound, width: width) - position(optimal.lowerBound, width: width))
                    .offset(x: position(optimal.lowerBound, width: width))
                Capsule()
                    .fill(CT.textBrandStrong)
                    .frame(width: 8)
                    .overlay(Capsule().stroke(.white, lineWidth: 2))
                    .offset(x: max(0, position(value, width: width) - 4))
            }
            .clipShape(Capsule())
        }
        .frame(height: height)
        .accessibilityElement()
        .accessibilityLabel("BCS \(value, specifier: "%.2f") de 5")
    }
}

#Preview {
    RangeBar(value: 3.25).padding()
}
