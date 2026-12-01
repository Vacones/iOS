//
//  FormTextField.swift
//  Vacones-AI
//
//  Created by Ximena Perez Escalante on 23/11/26.
//

import SwiftUI

/// Campo de formulario: etiqueta arriba,
/// contorno redondeado, ícono opcional a la izquierda y ojo para mostrar la contraseña.
struct FormTextField: View {
    private typealias CT = ColorTokens

    var label: String
    var prompt: String = ""
    @Binding var text: String
    var isSecure = false
    var keyboard: UIKeyboardType = .default
    var hint: String? = nil
    var axis: Axis = .horizontal
    /// Ícono SF Symbols a la izquierda (correo, candado).
    var systemImage: String? = nil
    /// Texto de ayuda gris debajo del campo ("Al menos 12 caracteres").
    var supportingText: String? = nil
    var labelFont: Font = .system(size: 13, weight: .semibold)

    @State private var isRevealed = false
    @FocusState private var isFocused: Bool

    var body: some View {
        VStack(alignment: .leading, spacing: 7) {
            if !label.isEmpty {
                Text(label)
                    .font(labelFont)
                    .foregroundStyle(CT.textHeading)
            }
            HStack(spacing: 10) {
                if let systemImage {
                    Image(systemName: systemImage)
                        .font(.system(size: 17))
                        .foregroundStyle(CT.textMuted)
                        .frame(width: 22)
                }
                Group {
                    if isSecure && !isRevealed {
                        SecureField(prompt, text: $text)
                    } else {
                        TextField(prompt, text: $text, axis: axis)
                            .keyboardType(keyboard)
                            .lineLimit(axis == .vertical ? 2...4 : 1...1)
                    }
                }
                .font(.system(size: 15))
                .foregroundStyle(CT.textHeading)
                .focused($isFocused)
                if isSecure {
                    Button {
                        isRevealed.toggle()
                    } label: {
                        Image(systemName: isRevealed ? "eye.slash" : "eye")
                            .font(.system(size: 16))
                            .foregroundStyle(CT.textMuted)
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel(isRevealed ? "Ocultar contraseña" : "Mostrar contraseña")
                }
            }
            .padding(.horizontal, 14)
            .padding(.vertical, axis == .vertical ? 14 : 0)
            .frame(minHeight: 54)
            .background(CT.surface, in: RoundedRectangle(cornerRadius: Radius.lg))
            .overlay(RoundedRectangle(cornerRadius: Radius.lg)
                .strokeBorder(isFocused ? CT.actionPrimary : ColorPrimitives.hairline, lineWidth: isFocused ? 2 : 1))
            if let hint {
                Text(hint)
                    .font(.system(size: 12))
                    .foregroundStyle(ColorPrimitives.errorRed)
            } else if let supportingText {
                Text(supportingText)
                    .font(.system(size: 12))
                    .foregroundStyle(CT.textMuted)
                    .padding(.leading, Spacing.lg)
            }
        }
    }
}

#Preview {
    VStack {
        FormTextField(label: "Correo Electrónico", prompt: "veterinario@ranchoelroble.com", text: .constant(""),
                      systemImage: "envelope")
        FormTextField(label: "Contraseña", text: .constant("abc"), isSecure: true, systemImage: "lock")
    }
    .padding()
}
