//
//  AnalysisLoadingCard.swift
//  Vacones-AI
//
//  Created by Ximena Perez Escalante on 24/11/26.
//

import SwiftUI

/// Tarjeta de carga del análisis BCS: ícono animado, fotos que se están analizando
/// y mensajes que van cambiando para que el usuario sepa que el proceso sigue.
struct AnalysisLoadingCard: View {
    private typealias CT = ColorTokens

    var photos: [UIImage] = []
    var messages: [String] = AnalysisLoadingCard.defaultMessages
    /// Segundos que se muestra cada mensaje.
    var interval: Double = 2.8

    static let defaultMessages = [
        "Subiendo tus fotos de forma segura…",
        "Revisando que las imágenes sean claras…",
        "Detectando el contorno de la vaca…",
        "Midiendo cadera, costillas y base de la cola…",
        "Calculando la condición corporal con IA…",
        "Ya casi está, preparando el resultado…"
    ]

    @State var index = 0
    @State var isPulsing = false

    var body: some View {
        VStack(spacing: Spacing.xl) {
            ZStack {
                Circle()
                    .fill(CT.focusRing.opacity(0.25))
                    .frame(width: 112, height: 112)
                    .scaleEffect(isPulsing ? 1.15 : 0.9)
                    .opacity(isPulsing ? 0.3 : 0.9)
                Circle()
                    .fill(CT.successBackground)
                    .frame(width: 84, height: 84)
                Image(systemName: "viewfinder")
                    .font(.system(size: 36, weight: .medium))
                    .foregroundStyle(CT.actionPrimary)
                    .symbolEffect(.pulse, options: .repeating)
            }
            .onAppear {
                withAnimation(.easeInOut(duration: 1.2).repeatForever(autoreverses: true)) { isPulsing = true }
            }

            VStack(spacing: Spacing.sm) {
                Text("Analizando tus imágenes")
                    .font(Typography.title2)
                    .foregroundStyle(CT.textHeading)
                Text(messages[index % messages.count])
                    .font(Typography.body)
                    .foregroundStyle(CT.textSecondary)
                    .multilineTextAlignment(.center)
                    .frame(minHeight: 40)
                    .id(index)
                    .transition(.asymmetric(insertion: .move(edge: .bottom).combined(with: .opacity),
                                            removal: .move(edge: .top).combined(with: .opacity)))
            }

            if !photos.isEmpty {
                HStack(spacing: Spacing.sm) {
                    ForEach(Array(photos.enumerated()), id: \.offset) { _, photo in
                        Image(uiImage: photo)
                            .resizable()
                            .scaledToFill()
                            .frame(width: 64, height: 64)
                            .clipShape(RoundedRectangle(cornerRadius: Radius.md))
                            .overlay(RoundedRectangle(cornerRadius: Radius.md).stroke(CT.focusRing, lineWidth: 2))
                    }
                }
            }

            HStack(spacing: 6) {
                ForEach(0..<messages.count, id: \.self) { i in
                    Capsule()
                        .fill(i == index % messages.count ? CT.actionPrimary : CT.surfaceSunken)
                        .frame(width: i == index % messages.count ? 18 : 6, height: 6)
                }
            }

            Text("Puede tardar hasta un par de minutos. No cierres la app.")
                .font(Typography.captionRegular)
                .foregroundStyle(CT.textMuted)
                .multilineTextAlignment(.center)
        }
        .padding(.vertical, Spacing.xxl)
        .padding(.horizontal, Spacing.lg)
        .frame(maxWidth: .infinity)
        .cardStyle(padding: 0, cornerRadius: Radius.xl)
        .task {
            while !Task.isCancelled {
                try? await Task.sleep(for: .seconds(interval))
                guard !Task.isCancelled else { break }
                withAnimation(.snappy) { index += 1 }
            }
        }
        .accessibilityElement(children: .combine)
    }
}

#Preview {
    AnalysisLoadingCard()
        .padding()
        .background(ColorTokens.background)
}
