//
//  TopBars.swift
//  Vacones-AI
//
//  Created by Ximena Perez Escalante on 01/12/26.
//

import SwiftUI

/// Barra blanca "CAETEC" con el tractor
struct CaetecTopBar<Trailing: View>: View {
    private typealias CT = ColorTokens

    var height: CGFloat = 56
    var onBrandTap: () -> Void = {}
    @ViewBuilder var trailing: () -> Trailing

    var body: some View {
        HStack(spacing: 0) {
            Button(action: onBrandTap) {
                HStack(spacing: 8) {
                    Image("CaetecTractor")
                        .resizable()
                        .scaledToFit()
                        .frame(width: 25, height: 25)
                    Text("CAETEC")
                        .font(.system(size: 17, weight: .bold))
                        .foregroundStyle(CT.textHeading)
                }
                .padding(.vertical, 8)
            }
            .buttonStyle(.plain)
            .accessibilityLabel("CAETEC, ir a Inicio")
            Spacer(minLength: Spacing.sm)
            trailing()
        }
        .padding(.horizontal, Spacing.lg)
        .frame(height: height)
        .background(CT.surface)
        .overlay(alignment: .bottom) { Rectangle().fill(CT.borderDefault).frame(height: 1) }
    }
}

extension CaetecTopBar where Trailing == EmptyView {
    init(height: CGFloat = 56, onBrandTap: @escaping () -> Void = {}) {
        self.init(height: height, onBrandTap: onBrandTap) { EmptyView() }
    }
}

/// Botón "Editar" gris claro de la barra de Perfil.
struct TopBarEditButton: View {
    var action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 5) {
                Image(systemName: "pencil")
                    .font(.system(size: 12, weight: .medium))
                Text("Editar")
                    .font(.system(size: 11, weight: .medium))
            }
            .foregroundStyle(ColorTokens.textHeading)
            .padding(.horizontal, 11)
            .padding(.vertical, 7)
            .background(Color(hex: 0xF4F7F4), in: RoundedRectangle(cornerRadius: 8))
        }
        .buttonStyle(.plain)
    }
}

/// Barra blanca con flecha de regreso, título y subtítulo
/// ("Escanear Vaca", "Configuración del Sistema", "Mi rancho", ficha de la vaca).
struct BackTitleBar<Trailing: View>: View {
    private typealias CT = ColorTokens

    var title: String
    var subtitle: String? = nil
    var subtitleDot = false
    var height: CGFloat = 58
    var onBack: (() -> Void)? = nil
    @ViewBuilder var trailing: () -> Trailing

    var body: some View {
        HStack(spacing: 11) {
            if let onBack {
                Button(action: onBack) {
                    Image(systemName: "arrow.left")
                        .font(.system(size: 20, weight: .medium))
                        .foregroundStyle(CT.textHeading)
                        .frame(width: 28, height: 28)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityLabel("Regresar")
            }
            VStack(alignment: .leading, spacing: 1) {
                Text(title)
                    .font(.system(size: 16, weight: .bold))
                    .foregroundStyle(CT.textHeading)
                    .lineLimit(1)
                if let subtitle {
                    Text(subtitleDot ? "● \(subtitle)" : subtitle)
                        .font(.system(size: subtitleDot ? 9 : 10, weight: subtitleDot ? .semibold : .regular))
                        .foregroundStyle(subtitleDot ? Color(hex: 0x475548) : CT.textMuted)
                        .lineLimit(1)
                }
            }
            Spacer(minLength: Spacing.sm)
            trailing()
        }
        .padding(.horizontal, Spacing.lg)
        .frame(height: height)
        .background(CT.surface)
        .overlay(alignment: .bottom) { Rectangle().fill(CT.borderDefault).frame(height: 1) }
    }
}

extension BackTitleBar where Trailing == EmptyView {
    init(title: String, subtitle: String? = nil, subtitleDot: Bool = false, height: CGFloat = 58,
         onBack: (() -> Void)? = nil) {
        self.init(title: title, subtitle: subtitle, subtitleDot: subtitleDot, height: height, onBack: onBack) { EmptyView() }
    }
}

#Preview {
    VStack(spacing: 0) {
        CaetecTopBar()
        CaetecTopBar { TopBarEditButton {} }
        BackTitleBar(title: "Escanear Vaca", subtitle: "CAETEC • Corral 1", onBack: {})
        Spacer()
    }
}
