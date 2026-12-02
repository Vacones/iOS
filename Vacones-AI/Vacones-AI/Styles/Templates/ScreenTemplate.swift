//
//  ScreenTemplate.swift
//  Vacones-AI
//
//  Created by Ximena Perez Escalante on 23/11/26.
//

import SwiftUI

/// Plantilla de las pantallas principales (pestañas): encabezado fijo arriba,
/// contenido desplazable con márgenes de 16 pt, error con reintento y carga inicial.
struct ScreenTemplate<Header: View, Content: View>: View {
    private typealias CT = ColorTokens

    var isLoading = false
    var errorMessage: String? = nil
    var onRefresh: (() async -> Void)? = nil
    @ViewBuilder var header: () -> Header
    @ViewBuilder var content: () -> Content

    var body: some View {
        VStack(spacing: 0) {
            header()
            ScrollView {
                VStack(alignment: .leading, spacing: Spacing.lg) {
                    if let errorMessage {
                        ErrorBanner(message: errorMessage, retry: onRefresh)
                    }
                    content()
                }
                .padding(.horizontal, Spacing.screen)
                .padding(.top, Spacing.lg)
                .padding(.bottom, Spacing.xxl)
            }
            .refreshable { await onRefresh?() }
            .overlay {
                if isLoading {
                    ProgressView()
                        .controlSize(.large)
                        .tint(CT.actionPrimary)
                }
            }
        }
        .background(CT.background.ignoresSafeArea())
        .toolbar(.hidden, for: .navigationBar)
    }
}

#Preview {
    ScreenTemplate(errorMessage: "No se pudo conectar con el servidor") {
        AppHeader(title: "CAETEC")
    } content: {
        GreetingCard(overline: "Panel", title: "Hola", message: "Contenido")
    }
}
