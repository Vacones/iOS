//
//  EmptyStateView.swift
//  Vacones-AI
//
//  Created by Ximena Perez Escalante on 23/11/26.
//

import SwiftUI

/// Mensaje para listas vacías, con acción opcional.
struct EmptyStateView: View {
    private typealias CT = ColorTokens

    var systemImage: String
    var title: String
    var message: String? = nil
    var actionTitle: String? = nil
    var action: (() -> Void)? = nil

    var body: some View {
        VStack(spacing: Spacing.md) {
            IconBadge(systemName: systemImage, size: 56, cornerRadius: Radius.xl)
            Text(title)
                .font(Typography.title3)
                .foregroundStyle(CT.textHeading)
            if let message {
                Text(message)
                    .font(Typography.bodySmall)
                    .foregroundStyle(CT.textSecondary)
                    .multilineTextAlignment(.center)
            }
            if let actionTitle, let action {
                Button(actionTitle, action: action)
                    .buttonStyle(.vaconesPrimaryCompact)
                    .padding(.top, Spacing.xs)
            }
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, Spacing.xl)
        .cardStyle()
    }
}

#Preview {
    EmptyStateView(systemImage: "pawprint.fill", title: "Aún no hay vacas",
                   message: "Registra la primera vaca del rancho.", actionTitle: "Registrar Vaca") {}
        .padding()
}
