//
//  SettingsRow.swift
//  Vacones-AI
//
//  Created by Ximena Perez Escalante on 23/11/26.
//

import SwiftUI

/// Fila de acción de Ajustes: fondo azul muy claro, ícono verde, título, subtítulo y chevron
struct SettingsRow: View {
    private typealias CT = ColorTokens

    var systemImage: String
    var title: String
    var subtitle: String? = nil
    var tint: Color = CT.textBrand
    var showsChevron = true

    var body: some View {
        HStack(spacing: 10) {
            PageIcon(name: systemImage, size: 20)
                .foregroundStyle(tint)
                .frame(width: 22)
            VStack(alignment: .leading, spacing: 1) {
                Text(title)
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundStyle(CT.textHeading)
                if let subtitle {
                    Text(subtitle)
                        .font(.system(size: 10))
                        .foregroundStyle(CT.textMuted)
                        .multilineTextAlignment(.leading)
                }
            }
            Spacer(minLength: 4)
            if showsChevron {
                Image(systemName: "chevron.right")
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundStyle(CT.textMuted)
            }
        }
        .padding(.horizontal, 11)
        .padding(.vertical, 12)
        .background(CT.surfaceInfo, in: RoundedRectangle(cornerRadius: 9))
        .contentShape(Rectangle())
    }
}

/// Tarjeta blanca de una sección de Ajustes (`SettingsSectionCard` de Android).
struct SettingsSectionCard<Content: View>: View {
    @ViewBuilder var content: () -> Content

    var body: some View {
        VStack(alignment: .leading, spacing: 0) { content() }
            .cardStyle(padding: 14, cornerRadius: 13, border: Color(hex: 0xDCE5DF))
    }
}

/// Título de sección con ícono verde y contador opcional ("Corrales  3").
struct SettingsSectionTitle: View {
    private typealias CT = ColorTokens

    var systemImage: String
    var title: String
    var count: String? = nil

    var body: some View {
        HStack(spacing: 7) {
            PageIcon(name: systemImage, size: 19)
                .foregroundStyle(CT.actionPrimary)
            Text(title)
                .font(.system(size: 15, weight: .bold))
                .foregroundStyle(CT.textHeading)
            Spacer(minLength: 0)
            if let count {
                Text(count)
                    .font(.system(size: 12))
                    .foregroundStyle(CT.textMuted)
            }
        }
    }
}

/// Botón rojo claro "Cerrar Sesión".
struct LogoutRowButton: View {
    var height: CGFloat = 43
    var action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 7) {
                Image(systemName: "rectangle.portrait.and.arrow.right")
                    .font(.system(size: 16))
                Text("Cerrar Sesión")
                    .font(.system(size: 12, weight: .semibold))
            }
            .foregroundStyle(ColorTokens.actionDestructive)
            .frame(maxWidth: .infinity)
            .frame(height: height)
            .background(Color(hex: 0xFFF5F5), in: RoundedRectangle(cornerRadius: 9))
            .overlay(RoundedRectangle(cornerRadius: 9).strokeBorder(Color(hex: 0xF1D4D4), lineWidth: 1))
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }
}

#Preview {
    SettingsSectionCard {
        SettingsSectionTitle(systemImage: "lock", title: "Seguridad y Cuenta")
        SettingsRow(systemImage: "lock", title: "Cambiar contraseña del sistema", subtitle: "Actualiza tu clave de acceso")
            .padding(.top, 13)
        LogoutRowButton {}.padding(.top, 12)
    }
    .padding()
}
