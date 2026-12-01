//
//  FilterChip.swift
//  Vacones-AI
//
//  Created by Ximena Perez Escalante on 23/11/26.
//

import SwiftUI

/// Chip de filtro en cápsula con contador opcional ("Todos 148", "Atención requerida 3").
struct FilterChip: View {
    private typealias CT = ColorTokens

    var title: String
    var count: Int? = nil
    var isSelected: Bool
    var isAlert = false
    var action: () -> Void

    private var foreground: Color {
        if isSelected { return CT.textOnAction }
        return isAlert ? CT.actionDestructive : CT.textSecondary
    }

    var body: some View {
        Button(action: action) {
            HStack(spacing: 6) {
                if isAlert && !isSelected {
                    Circle().fill(CT.actionDestructive).frame(width: 8, height: 8)
                }
                Text(title)
                    .font(isSelected ? Typography.labelBold : Typography.label)
                    .tracking(0.3)
                if let count {
                    Text("\(count)")
                        .font(Typography.caption)
                        .padding(.horizontal, 6)
                        .background(
                            isSelected ? Color.white.opacity(0.2)
                                : (isAlert ? CT.actionDestructive.opacity(0.1) : .clear),
                            in: Capsule())
                        .foregroundStyle(isSelected ? CT.textOnAction : (isAlert ? CT.actionDestructive : CT.textMuted))
                }
            }
            .foregroundStyle(foreground)
            .padding(.horizontal, 14)
            .padding(.vertical, 7)
            .background(isSelected ? CT.actionPrimary : CT.surface, in: Capsule())
            .overlay(Capsule().stroke(
                isSelected ? .clear : (isAlert ? CT.actionDestructive.opacity(0.3) : ColorPrimitives.gray200),
                lineWidth: 1))
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }
}

/// Fila desplazable de chips.
struct FilterChipRow<Content: View>: View {
    @ViewBuilder var content: () -> Content

    var body: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: Spacing.sm) { content() }
                .padding(.horizontal, Spacing.screen)
                .padding(.vertical, Spacing.xs)
        }
        .padding(.horizontal, -Spacing.screen)
    }
}

#Preview {
    FilterChipRow {
        FilterChip(title: "Todos", count: 148, isSelected: true) {}
        FilterChip(title: "Atención requerida", count: 3, isSelected: false, isAlert: true) {}
        FilterChip(title: "Corral 1", count: 84, isSelected: false) {}
    }
    .padding()
}
