//
//  DetailTemplate.swift
//  Vacones-AI
//
//  Created by Ximena Perez Escalante on 23/11/26.
//

import SwiftUI

/// Plantilla de pantallas de detalle: barra de navegación con regreso, contenido
/// desplazable y, opcionalmente, un botón principal fijo abajo ("Realizar Nuevo Escaneo").
struct DetailTemplate<Content: View, Dock: View>: View {
    private typealias CT = ColorTokens

    var title: String
    var subtitle: String? = nil
    var isLoading = false
    var errorMessage: String? = nil
    var onRefresh: (() async -> Void)? = nil
    @ViewBuilder var content: () -> Content
    @ViewBuilder var dock: () -> Dock

    var body: some View {
        VStack(spacing: 0) {
            scrollContent
            // El botón fijo va debajo del scroll (no en safeAreaInset) para que no quede
            // oculto bajo la barra inferior de MainTabView.
            if Dock.self != EmptyView.self {
                dock()
                    .padding(.horizontal, Spacing.screen)
                    .padding(.vertical, Spacing.sm)
                    .frame(maxWidth: .infinity)
                    .background(CT.background)
                    .overlay(alignment: .top) { Rectangle().fill(CT.borderSubtle).frame(height: 1) }
            }
        }
        .background(CT.background.ignoresSafeArea())
        .navTitleBar(title, subtitle: subtitle)
    }

    private var scrollContent: some View {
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
}

extension DetailTemplate where Dock == EmptyView {
    init(title: String, subtitle: String? = nil, isLoading: Bool = false, errorMessage: String? = nil,
         onRefresh: (() async -> Void)? = nil, @ViewBuilder content: @escaping () -> Content) {
        self.init(title: title, subtitle: subtitle, isLoading: isLoading, errorMessage: errorMessage,
                  onRefresh: onRefresh, content: content) { EmptyView() }
    }
}
