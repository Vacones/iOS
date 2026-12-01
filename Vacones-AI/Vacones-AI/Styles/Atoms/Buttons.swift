//
//  Buttons.swift
//  Vacones-AI
//
//  Created by Ximena Perez Escalante on 23/11/26.
//

import SwiftUI

/// Botón verde lleno ("Registrar Vaca", "Guardar en Ficha de Ganado")
struct PrimaryButtonStyle: ButtonStyle {
    private typealias CT = ColorTokens

    var fullWidth = true
    var height: CGFloat = 52
    var cornerRadius: CGFloat = Radius.lg
    var color: Color = CT.actionPrimary
    var font: Font? = nil
    @Environment(\.isEnabled) private var isEnabled

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(font ?? (fullWidth ? .system(size: 15, weight: .bold) : .system(size: 11, weight: .bold)))
            .foregroundStyle(isEnabled ? CT.textOnAction : CT.textHeading.opacity(0.38))
            .padding(.horizontal, fullWidth ? Spacing.lg : 11)
            .frame(maxWidth: fullWidth ? .infinity : nil)
            .frame(height: height)
            .background(isEnabled ? color : CT.textHeading.opacity(0.12),
                        in: RoundedRectangle(cornerRadius: cornerRadius))
            .opacity(configuration.isPressed ? 0.85 : 1)
    }
}

/// Botón con contorno y texto verde (el `OutlinedButton` de Android).
struct OutlinedButtonStyle: ButtonStyle {
    private typealias CT = ColorTokens

    var height: CGFloat = 44
    @Environment(\.isEnabled) private var isEnabled

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.system(size: 14, weight: .medium))
            .foregroundStyle(isEnabled ? CT.textBrand : CT.textMuted)
            .padding(.horizontal, Spacing.lg)
            .frame(maxWidth: .infinity)
            .frame(height: height)
            .background(Color.clear, in: Capsule())
            .overlay(Capsule().stroke(CT.borderDefault, lineWidth: 1))
            .contentShape(Capsule())
            .opacity(configuration.isPressed ? 0.6 : 1)
    }
}

/// Botón con borde verde ("Realizar Nuevo Análisis").
struct SecondaryButtonStyle: ButtonStyle {
    private typealias CT = ColorTokens

    var fullWidth = true
    var height: CGFloat = 48

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(fullWidth ? Typography.title3 : Typography.label)
            .foregroundStyle(CT.textBrand)
            .padding(.horizontal, fullWidth ? Spacing.lg : 10)
            .frame(maxWidth: fullWidth ? .infinity : nil)
            .frame(height: height)
            .background(CT.surface, in: RoundedRectangle(cornerRadius: fullWidth ? Radius.lg : Radius.md))
            .overlay(RoundedRectangle(cornerRadius: fullWidth ? Radius.lg : Radius.md)
                .stroke(fullWidth ? CT.textBrand : CT.borderSubtle, lineWidth: fullWidth ? 1.5 : 1))
            .opacity(configuration.isPressed ? 0.7 : 1)
    }
}

/// Botón rojo suave ("Cerrar Sesión").
struct DestructiveButtonStyle: ButtonStyle {
    private typealias CT = ColorTokens

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(Typography.title3)
            .foregroundStyle(CT.actionDestructive)
            .frame(maxWidth: .infinity)
            .frame(height: 48)
            .background(CT.errorBackground, in: RoundedRectangle(cornerRadius: Radius.lg))
            .overlay(RoundedRectangle(cornerRadius: Radius.lg).stroke(CT.errorBorder, lineWidth: 1))
            .opacity(configuration.isPressed ? 0.7 : 1)
    }
}

extension ButtonStyle where Self == PrimaryButtonStyle {
    static var vaconesPrimary: PrimaryButtonStyle { PrimaryButtonStyle() }
    static var vaconesPrimaryCompact: PrimaryButtonStyle { PrimaryButtonStyle(fullWidth: false, height: 39, cornerRadius: 10) }
    /// "Iniciar Sesión": verde oscuro y 54 pt de alto.
    static var vaconesLogin: PrimaryButtonStyle {
        PrimaryButtonStyle(height: 54, color: ColorTokens.actionStrong, font: .system(size: 15, weight: .semibold))
    }
}

extension ButtonStyle where Self == OutlinedButtonStyle {
    static var vaconesOutlined: OutlinedButtonStyle { OutlinedButtonStyle() }
}

extension ButtonStyle where Self == SecondaryButtonStyle {
    static var vaconesSecondary: SecondaryButtonStyle { SecondaryButtonStyle() }
    static var vaconesSecondaryCompact: SecondaryButtonStyle { SecondaryButtonStyle(fullWidth: false, height: 28) }
}

extension ButtonStyle where Self == DestructiveButtonStyle {
    static var vaconesDestructive: DestructiveButtonStyle { DestructiveButtonStyle() }
}

#Preview {
    VStack(spacing: 12) {
        Button("Guardar en Ficha de Ganado") {}.buttonStyle(.vaconesPrimary)
        Button("Registrar Vaca") {}.buttonStyle(.vaconesPrimaryCompact)
        Button("Realizar Nuevo Análisis") {}.buttonStyle(.vaconesSecondary)
        Button("Cerrar Sesión") {}.buttonStyle(.vaconesDestructive)
    }
    .padding()
}
