//
//  ErrorBanner.swift
//  Vacones-AI
//
//  Created by Ximena Perez Escalante on 23/11/26.
//

import SwiftUI

/// Aviso de error con botón para reintentar.
struct ErrorBanner: View {
    private typealias CT = ColorTokens

    var message: String
    var retry: (() async -> Void)? = nil

    var body: some View {
        HStack(alignment: .top, spacing: Spacing.md) {
            Image(systemName: "exclamationmark.triangle.fill")
                .foregroundStyle(CT.errorForeground)
            Text(message)
                .font(Typography.bodySmall)
                .foregroundStyle(CT.errorText)
                .frame(maxWidth: .infinity, alignment: .leading)
            if let retry {
                Button("Reintentar") { Task { await retry() } }
                    .font(Typography.labelBold)
                    .foregroundStyle(CT.errorForeground)
            }
        }
        .padding(Spacing.md)
        .background(CT.errorBackground, in: RoundedRectangle(cornerRadius: Radius.lg))
        .overlay(RoundedRectangle(cornerRadius: Radius.lg).stroke(CT.errorBorder, lineWidth: 1))
    }
}

#Preview {
    ErrorBanner(message: "No se pudo conectar con el servidor") {}
        .padding()
}
