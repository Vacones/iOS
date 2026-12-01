//
//  NoticeBanner.swift
//  Vacones-AI
//
//  Created by Ximena Perez Escalante on 24/11/26.
//

import SwiftUI

/// Aviso con ícono, título y texto, coloreado según `StatusLevel`.
struct NoticeBanner: View {
    var title: String
    var message: String
    var systemImage: String = "info.circle.fill"
    var level: StatusLevel = .warning

    var body: some View {
        HStack(alignment: .top, spacing: Spacing.md) {
            Image(systemName: systemImage)
                .font(.system(size: 18))
                .foregroundStyle(level.solid)
            VStack(alignment: .leading, spacing: Spacing.xxs) {
                Text(title)
                    .font(Typography.bodyStrong)
                Text(message)
                    .font(Typography.bodySmall)
            }
            .foregroundStyle(level.foreground)
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .padding(Spacing.md)
        .background(level.background, in: RoundedRectangle(cornerRadius: Radius.lg))
        .overlay(RoundedRectangle(cornerRadius: Radius.lg).stroke(level.border, lineWidth: 1))
    }
}

#Preview {
    NoticeBanner(title: "El BCS podría ser mayor",
                 message: "El modelo llegó a su valor máximo (3.75).",
                 systemImage: "exclamationmark.triangle.fill")
        .padding()
}
