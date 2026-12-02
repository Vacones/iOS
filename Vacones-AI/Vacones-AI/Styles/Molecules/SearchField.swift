//
//  SearchField.swift
//  Vacones-AI
//
//  Created by Ximena Perez Escalante on 23/11/26.
//

import SwiftUI

/// Campo de búsqueda con lupa ("Buscar por arete, nombre o corral...").
struct SearchField: View {
    private typealias CT = ColorTokens

    var prompt: String
    @Binding var text: String
    var height: CGFloat = 43
    var cornerRadius: CGFloat = 11

    var body: some View {
        HStack(spacing: 9) {
            Image(systemName: "magnifyingglass")
                .font(.system(size: 15, weight: .medium))
                .foregroundStyle(CT.textMuted)
            TextField(prompt, text: $text)
                .font(.system(size: height > 46 ? 13 : 12))
                .foregroundStyle(CT.textHeading)
                .textInputAutocapitalization(.never)
                .autocorrectionDisabled()
            if !text.isEmpty {
                Button {
                    text = ""
                } label: {
                    Image(systemName: "xmark.circle.fill")
                        .foregroundStyle(CT.textMuted)
                }
                .accessibilityLabel("Borrar búsqueda")
            }
        }
        .padding(.horizontal, 12)
        .frame(height: height)
        .background(CT.surface, in: RoundedRectangle(cornerRadius: cornerRadius))
        .overlay(RoundedRectangle(cornerRadius: cornerRadius).strokeBorder(ColorPrimitives.hairline, lineWidth: 1))
    }
}

#Preview {
    SearchField(prompt: "Buscar por arete, nombre o corral...", text: .constant(""))
        .padding()
}
