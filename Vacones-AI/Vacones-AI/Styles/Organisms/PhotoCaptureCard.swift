//
//  PhotoCaptureCard.swift
//  Vacones-AI
//
//  Created by Ximena Perez Escalante on 23/11/26.
//

import SwiftUI

/// Visor de captura: las 3 fotos del análisis con las esquinas guía del diseño.
struct PhotoCaptureCard: View {
    private typealias CT = ColorTokens

    var photos: [UIImage]
    var required: Int
    var onRemove: (Int) -> Void

    var body: some View {
        VStack(spacing: Spacing.md) {
            ZStack {
                RoundedRectangle(cornerRadius: Radius.xl).fill(Color(hex: 0x1C2420))
                if let last = photos.last {
                    Image(uiImage: last)
                        .resizable()
                        .scaledToFill()
                        .clipShape(RoundedRectangle(cornerRadius: Radius.xl))
                } else {
                    VStack(spacing: Spacing.sm) {
                        Image(systemName: "viewfinder")
                            .font(.system(size: 44, weight: .light))
                        Text("Toma \(required) fotos del costado y la grupa de la vaca")
                            .font(Typography.bodySmall)
                            .multilineTextAlignment(.center)
                    }
                    .foregroundStyle(.white.opacity(0.8))
                    .padding(Spacing.xl)
                }
                ViewfinderCorners()
                    .stroke(CT.focusRing, style: StrokeStyle(lineWidth: 3, lineCap: .round))
                    .padding(Spacing.md)
            }
            .frame(height: 340)
            .clipped()

            HStack(spacing: Spacing.sm) {
                ForEach(0..<required, id: \.self) { index in
                    slot(index)
                }
            }
        }
    }

    @ViewBuilder private func slot(_ index: Int) -> some View {
        if index < photos.count {
            Image(uiImage: photos[index])
                .resizable()
                .scaledToFill()
                .frame(maxWidth: .infinity)
                .frame(height: 72)
                .clipShape(RoundedRectangle(cornerRadius: Radius.md))
                .overlay(alignment: .topTrailing) {
                    Button {
                        onRemove(index)
                    } label: {
                        Image(systemName: "xmark.circle.fill")
                            .symbolRenderingMode(.palette)
                            .foregroundStyle(.white, .black.opacity(0.6))
                    }
                    .padding(Spacing.xs)
                    .accessibilityLabel("Quitar foto \(index + 1)")
                }
        } else {
            VStack(spacing: Spacing.xxs) {
                Image(systemName: "camera")
                Text("Foto \(index + 1)").font(Typography.micro)
            }
            .foregroundStyle(CT.textMuted)
            .frame(maxWidth: .infinity)
            .frame(height: 72)
            .background(CT.surfaceMuted, in: RoundedRectangle(cornerRadius: Radius.md))
            .overlay(RoundedRectangle(cornerRadius: Radius.md)
                .stroke(CT.borderStrong.opacity(0.4), style: StrokeStyle(lineWidth: 1, dash: [4])))
        }
    }
}

/// Las cuatro esquinas del visor.
struct ViewfinderCorners: Shape {
    var length: CGFloat = 22

    func path(in rect: CGRect) -> Path {
        var p = Path()
        let l = length
        p.move(to: CGPoint(x: rect.minX, y: rect.minY + l)); p.addLine(to: CGPoint(x: rect.minX, y: rect.minY)); p.addLine(to: CGPoint(x: rect.minX + l, y: rect.minY))
        p.move(to: CGPoint(x: rect.maxX - l, y: rect.minY)); p.addLine(to: CGPoint(x: rect.maxX, y: rect.minY)); p.addLine(to: CGPoint(x: rect.maxX, y: rect.minY + l))
        p.move(to: CGPoint(x: rect.maxX, y: rect.maxY - l)); p.addLine(to: CGPoint(x: rect.maxX, y: rect.maxY)); p.addLine(to: CGPoint(x: rect.maxX - l, y: rect.maxY))
        p.move(to: CGPoint(x: rect.minX + l, y: rect.maxY)); p.addLine(to: CGPoint(x: rect.minX, y: rect.maxY)); p.addLine(to: CGPoint(x: rect.minX, y: rect.maxY - l))
        return p
    }
}

#Preview {
    PhotoCaptureCard(photos: [], required: 3) { _ in }
        .padding()
}
