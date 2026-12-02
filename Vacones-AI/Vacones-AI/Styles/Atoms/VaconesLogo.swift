//
//  VaconesLogo.swift
//  Vacones-AI
//
//  Created by Ximena Perez Escalante on 23/11/26.
//

import SwiftUI

/// Logo de Vacones
struct VaconesLogo: View {
    private typealias CT = ColorTokens

    var size: CGFloat = 72
    var cornerRadius: CGFloat = Radius.xl

    var body: some View {
        Image("VaconesLogo")
            .resizable()
            .interpolation(.high)
            .scaledToFit()
            .frame(width: size, height: size)
            .background(Color.white)
            .clipShape(RoundedRectangle(cornerRadius: cornerRadius))
            .overlay(RoundedRectangle(cornerRadius: cornerRadius).stroke(ColorPrimitives.gray200, lineWidth: 1))
            .accessibilityLabel("Vacones")
    }
}

#Preview {
    HStack {
        VaconesLogo(size: 36, cornerRadius: Radius.lg)
        VaconesLogo(size: 120)
    }
}
