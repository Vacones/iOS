//
//  BottomNavBar.swift
//  Vacones-AI
//
//  Created by Ximena Perez Escalante on 23/11/26.
//

import SwiftUI

/// Pestañas de la app, en el mismo orden que Android. "Analizar" es la pestaña central.
enum AppTab: Hashable, CaseIterable {
    case home, cattle, analyze, history, settings

    var title: String {
        switch self {
        case .home:     "Inicio"
        case .cattle:   "Mi Ganado"
        case .analyze:  "Analizar"
        case .history:  "Historial"
        case .settings: "Ajustes"
        }
    }

    var systemImage: String {
        switch self {
        case .home:     "house"
        case .cattle:   "pawprint"
        case .analyze:  "camera.fill"
        case .history:  "clock.arrow.circlepath"
        case .settings: "gearshape"
        }
    }
}

/// Barra inferior de Android: base blanca de 72 pt con línea arriba y el botón
/// "Analizar" elevado al centro (círculo verde con anillo menta).
struct BottomNavBar: View {
    private typealias CT = ColorTokens

    @Binding var selection: AppTab
    /// Se llama al tocar una pestaña; `wasActive` es `true` si ya estaba elegida.
    var onSelect: (_ tab: AppTab, _ wasActive: Bool) -> Void = { _, _ in }

    var body: some View {
        ZStack(alignment: .top) {
            HStack(spacing: 0) {
                item(.home)
                item(.cattle)
                Color.clear.frame(maxWidth: .infinity)
                item(.history)
                item(.settings)
            }
            .frame(height: 72)
            .background {
                CT.surface
                    .ignoresSafeArea(edges: .bottom)
                    .overlay(alignment: .top) { Rectangle().fill(CT.borderDefault).frame(height: 1) }
            }
            .padding(.top, 16)

            analyzeButton
        }
        .frame(height: 88)
    }

    private func item(_ tab: AppTab) -> some View {
        let isActive = selection == tab
        let tint = isActive ? CT.actionPrimary : ColorPrimitives.navInk
        return Button {
            selection = tab
            onSelect(tab, isActive)
        } label: {
            VStack(spacing: 2) {
                Group {
                    if tab == .cattle {
                        Image("NavCow")
                            .renderingMode(.template)
                            .resizable()
                            .scaledToFit()
                            .frame(width: 23, height: 23)
                    } else {
                        Image(systemName: tab.systemImage)
                            .font(.system(size: 21, weight: .regular))
                    }
                }
                .frame(height: 26)
                Text(tab.title)
                    .font(.system(size: 10, weight: isActive ? .bold : .semibold))
                    .lineLimit(1)
            }
            .foregroundStyle(tint)
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(isActive ? .isSelected : [])
    }

    private var analyzeButton: some View {
        Button {
            let wasActive = selection == .analyze
            selection = .analyze
            onSelect(.analyze, wasActive)
        } label: {
            VStack(spacing: 2) {
                Image(systemName: "camera.fill")
                    .font(.system(size: 26))
                    .foregroundStyle(.white)
                    .frame(width: 64, height: 64)
                    .background(CT.actionPrimary, in: Circle())
                    .overlay(Circle().strokeBorder(CT.focusRing, lineWidth: 4))
                    .shadow(color: .black.opacity(0.25), radius: 4, y: 2)
                Text("Analizar")
                    .font(.system(size: 11, weight: .bold))
                    .foregroundStyle(CT.actionPrimary)
            }
            .frame(width: 78)
        }
        .buttonStyle(.plain)
        .accessibilityLabel("Analizar vaca")
        .accessibilityAddTraits(selection == .analyze ? .isSelected : [])
    }
}

#Preview {
    VStack {
        Spacer()
        BottomNavBar(selection: .constant(.home))
    }
    .background(ColorTokens.background)
}
