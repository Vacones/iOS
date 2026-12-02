//
//  StatusTag.swift
//  Vacones-AI
//
//  Created by Ximena Perez Escalante on 22/11/26.
//

import SwiftUI

struct StatusTag: View {
    private typealias CT = ColorTokens
    
    var text: String
    /// Nivel de `StatusLevel` (0 éxito, 1 advertencia, 2 atención, 3 error, 4 neutro).
    var status: Int = 0
    
    private var level: StatusLevel { StatusLevel(rawValue: status) ?? .success }
    
    var body: some View {
        HStack(spacing: Spacing.xs) {
            StatusCircle(color: status)
            Text(text)
        }
        .font(Typography.micro)
        .foregroundStyle(level.foreground)
        .padding(.horizontal, 9)
        .padding(.vertical, 3)
        .background(level.background, in: Capsule())
        .overlay(Capsule().stroke(level.border, lineWidth: 1))
    }
}

#Preview {
    VStack {
        StatusTag(text: "Óptimo")
        StatusTag(text: "Delgada", status: 1)
        StatusTag(text: "Sobrepeso leve", status: 2)
        StatusTag(text: "Atención", status: 3)
    }
}
