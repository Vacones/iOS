//
//  MainTabView.swift
//  Vacones-AI
//
//  Created by Ximena Perez Escalante on 23/11/26.
//

import SwiftUI

/// Contenedor de las cinco pestañas
/// (Inicio, Mi Ganado, Analizar, Historial y Ajustes). Cada pestaña tiene su propia pila
/// de navegación y conserva su estado al cambiar.
struct MainTabView: View {
    let ranch: Ranch
    var onLogout: () -> Void = {}

    @Environment(MainNavigator.self) private var navigator
    @State private var visited: Set<AppTab> = [.home]

    init(ranch: Ranch, onLogout: @escaping () -> Void = {}) {
        self.ranch = ranch
        self.onLogout = onLogout
    }

    var body: some View {
        @Bindable var navigator = navigator
        // La barra va en un VStack (no en safeAreaInset) para que el contenido de cada
        // pantalla, incluidos los botones fijos de abajo, termine justo encima de ella.
        VStack(spacing: 0) {
            tabs
            if !navigator.isBarHidden {
                BottomNavBar(selection: $navigator.selection) { tab, wasActive in
                    // Inicio desde el perfil regresa a la raíz de Inicio.
                    if tab == .home && wasActive { navigator.goHome() }
                }
            }
        }
        .ignoresSafeArea(.keyboard)
        .onAppear { visited.insert(navigator.selection) }
        .onChange(of: navigator.selection) { _, tab in visited.insert(tab) }
    }

    private var tabs: some View {
        ZStack {
            ForEach(AppTab.allCases, id: \.self) { tab in
                if visited.contains(tab) {
                    NavigationStack {
                        root(for: tab)
                    }
                    .id(tab == .home ? "home-\(navigator.homeResetToken)" : "\(tab)")
                    .opacity(navigator.selection == tab ? 1 : 0)
                    .allowsHitTesting(navigator.selection == tab)
                    .accessibilityHidden(navigator.selection != tab)
                }
            }
        }
    }

    @ViewBuilder private func root(for tab: AppTab) -> some View {
        switch tab {
        case .home:     DashboardView(ranch: ranch, onLogout: onLogout)
        case .cattle:   CowsView(ranch: ranch)
        case .analyze:  BCSAnalysisView(ranch: ranch)
        case .history:  AnalysisHistoryView(ranch: ranch)
        case .settings: ProfileView(ranch: ranch, onLogout: onLogout)
        }
    }
}

extension View {
    /// Oculta la barra inferior mientras la pantalla está visible (Mi rancho, Invitaciones)
    func hidesBottomBar() -> some View { modifier(HidesBottomBar()) }
}

private struct HidesBottomBar: ViewModifier {
    @Environment(MainNavigator.self) private var navigator: MainNavigator?

    func body(content: Content) -> some View {
        content
            .onAppear { navigator?.isBarHidden = true }
            .onDisappear { navigator?.isBarHidden = false }
    }
}
