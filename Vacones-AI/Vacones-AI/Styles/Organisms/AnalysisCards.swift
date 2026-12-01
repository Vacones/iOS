//
//  AnalysisCards.swift
//  Vacones-AI
//
//  Created by Ximena Perez Escalante on 01/12/26.
//

import SwiftUI

struct CameraGuidesOverlay: View {
    var body: some View {
        ViewfinderCorners(length: 18)
            .stroke(Color(hex: 0x9AF4B9), lineWidth: 2)
            .padding(12)
            .allowsHitTesting(false)
    }
}

/// Etiqueta translúcida sobre la cámara ("Cámara en vivo", "Grupa visible").
struct CameraOverlayLabel: View {
    var text: String
    var fontSize: CGFloat = 10

    var body: some View {
        Text(text)
            .font(.system(size: fontSize))
            .foregroundStyle(.white)
            .padding(.horizontal, 11)
            .padding(.vertical, 4)
            .background(Color(hex: 0x133E22, opacity: 0.67), in: Capsule())
    }
}

/// Las tres fotos del análisis con su número y la X para quitarlas (`PhotoReviewStrip`).
struct PhotoReviewStrip: View {
    private typealias CT = ColorTokens

    var photos: [UIImage]
    var isEnabled = true
    var onRemove: (Int) -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 9) {
            HStack {
                Text("Fotos del análisis")
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundStyle(CT.textHeading)
                Spacer()
                Text("\(photos.count) / 3 listas")
                    .font(.system(size: 11, weight: .semibold))
                    .foregroundStyle(photos.count == 3 ? CT.actionPrimary : CT.textMuted)
            }
            HStack(spacing: 8) {
                ForEach(0..<3, id: \.self) { index in
                    slot(index)
                }
            }
        }
        .padding(11)
        .background(CT.surface, in: RoundedRectangle(cornerRadius: 12))
        .overlay(RoundedRectangle(cornerRadius: 12).strokeBorder(CT.borderDefault, lineWidth: 1))
    }

    private func slot(_ index: Int) -> some View {
        let photo = photos.indices.contains(index) ? photos[index] : nil
        return ZStack {
            Rectangle().fill(photo == nil ? Color(hex: 0xF0F4F0) : Color(hex: 0x244D2D))
            if let photo {
                Image(uiImage: photo).resizable().scaledToFill()
            } else {
                VStack(spacing: 2) {
                    Image(systemName: "photo.badge.plus")
                        .font(.system(size: 20))
                    Text("Foto \(index + 1)").font(.system(size: 10))
                }
                .foregroundStyle(CT.textMuted)
            }
        }
        .frame(maxWidth: .infinity)
        .frame(height: 93)
        .clipShape(RoundedRectangle(cornerRadius: 9))
        .overlay(RoundedRectangle(cornerRadius: 9)
            .strokeBorder(photo == nil ? Color(hex: 0xCED9CE) : CT.actionPrimary, lineWidth: 1))
        .overlay(alignment: .bottomLeading) {
            if photo != nil {
                Text("\(index + 1)")
                    .font(.system(size: 10))
                    .foregroundStyle(.white)
                    .padding(.horizontal, 7)
                    .padding(.vertical, 3)
                    .background(CT.actionPrimary, in: Capsule())
                    .padding(5)
            }
        }
        .overlay(alignment: .topTrailing) {
            if photo != nil {
                Button { onRemove(index) } label: {
                    Image(systemName: "xmark")
                        .font(.system(size: 10, weight: .bold))
                        .foregroundStyle(.white)
                        .frame(width: 20, height: 20)
                        .background(Color.black.opacity(0.73), in: Circle())
                }
                .buttonStyle(.plain)
                .disabled(!isEnabled)
                .padding(4)
                .accessibilityLabel("Quitar foto \(index + 1)")
            }
        }
    }
}

/// "Recomendaciones para máxima precisión" con enlace a la guía completa.
struct RecommendationsCard: View {
    private typealias CT = ColorTokens

    var onOpenGuide: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 5) {
            Text("Recomendaciones para máxima precisión")
                .font(.system(size: 12, weight: .bold))
                .foregroundStyle(CT.textHeading)
                .padding(.bottom, 3)
            Group {
                Text("1  Encuadra la grupa completa desde atrás. Evita cortar la columna, las ancas o los isquiones.")
                Text("2  Busca luz uniforme; evita sombras duras, lodo y objetos que tapen al animal.")
                Text("3  Toma tres fotos nítidas de la misma vaca antes de analizar.")
            }
            .font(.system(size: 11))
            .foregroundStyle(CT.textHeading)
            Button("Ver la guía completa", action: onOpenGuide)
                .font(.system(size: 11, weight: .bold))
                .foregroundStyle(CT.actionPrimary)
                .padding(.top, 3)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(14)
        .background(CT.surface, in: RoundedRectangle(cornerRadius: 11))
        .overlay(RoundedRectangle(cornerRadius: 11).strokeBorder(CT.borderDefault, lineWidth: 1))
    }
}

/// Pantalla de espera mientras la IA analiza 
struct AnalysisProgressView: View {
    var cowName: String

    private let messages = [
        "Preparando todo para tu análisis…",
        "Revisando las fotografías…",
        "Analizando la condición corporal…",
        "Afinando el resultado…",
        "Casi todo listo…",
        "Gracias por esperar…",
        "Seguimos trabajando en tu análisis…"
    ]

    @State private var index = 0
    @State private var visible = true

    var body: some View {
        VStack(spacing: 20) {
            VStack(spacing: 0) {
                Image(systemName: "sparkles")
                    .font(.system(size: 34))
                    .foregroundStyle(Color(hex: 0x0D512D))
                    .frame(width: 82, height: 82)
                    .background(Color(hex: 0xDBF7E5), in: Circle())
                Text("Analizando vaca")
                    .font(.system(size: 23, weight: .bold))
                    .foregroundStyle(.white)
                    .padding(.top, 24)
                Text(cowName)
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundStyle(Color(hex: 0xB8F4CC))
                    .padding(.top, 7)
                Text(messages[index])
                    .font(.system(size: 14))
                    .foregroundStyle(Color(hex: 0xE4F5E8))
                    .multilineTextAlignment(.center)
                    .opacity(visible ? 1 : 0)
                    .frame(minHeight: 48)
                    .padding(.top, 29)
                Capsule()
                    .fill(Color(hex: 0x9AF4B9))
                    .frame(width: 92, height: 3)
                    .padding(.top, 26)
            }
            .frame(maxWidth: .infinity)
            .padding(.horizontal, 25)
            .padding(.vertical, 41)
            .background(LinearGradient(colors: [Color(hex: 0x0B3C24), Color(hex: 0x17623B)],
                                       startPoint: .top, endPoint: .bottom),
                        in: RoundedRectangle(cornerRadius: 24))
            Text("El resultado aparecerá aquí cuando termine el análisis.")
                .font(.system(size: 11))
                .foregroundStyle(Color(hex: 0x3A6349))
                .multilineTextAlignment(.center)
        }
        .padding(19)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color(hex: 0xF0F8F1))
        .task {
            while !Task.isCancelled {
                try? await Task.sleep(for: .milliseconds(1200))
                withAnimation(.easeInOut(duration: 0.25)) { visible = false }
                try? await Task.sleep(for: .milliseconds(300))
                index = index < messages.count - 1 ? index + 1 : messages.count - 2
                withAnimation(.easeInOut(duration: 0.25)) { visible = true }
            }
        }
        .accessibilityElement(children: .combine)
    }
}

/// Escala 1–5 con las cinco bandas de color y el marcador del BCS.
struct BCSScaleBar: View {
    var bcs: Double?

    private let danger = Color(hex: 0xB64242)
    private let amber = Color(hex: 0xF1BC4D)

    var body: some View {
        GeometryReader { geo in
            ZStack(alignment: .leading) {
                HStack(spacing: 3) {
                    ForEach(Array([danger, amber, ColorTokens.actionPrimary, amber, danger].enumerated()), id: \.offset) { _, band in
                        RoundedRectangle(cornerRadius: 3).fill(band).frame(height: 11)
                    }
                }
                if let bcs {
                    let ratio = min(max((bcs - 1) / 4, 0), 1)
                    Circle()
                        .fill(ColorTokens.textHeading)
                        .overlay(Circle().strokeBorder(.white, lineWidth: 2))
                        .frame(width: 10, height: 10)
                        .offset(x: (geo.size.width - 10) * ratio)
                }
            }
            .frame(height: 20)
        }
        .frame(height: 20)
    }
}

/// Ficha de la vaca en el resultado (`CowResultCard` de Android).
struct CowResultCard: View {
    private typealias CT = ColorTokens

    var cow: Cow?
    var lactationDays: Int?
    var isLoadingLactation = false

    private var lactationText: String {
        if isLoadingLactation { return "Consultando lactancia…" }
        guard let days = lactationDays else { return "Sin lactancia activa registrada" }
        switch days {
        case ...101: return "Primer tercio de lactancia (Días en leche: \(days))"
        case ...203: return "Segundo tercio de lactancia (Días en leche: \(days))"
        case ...305: return "Tercer tercio de lactancia (Días en leche: \(days))"
        default:     return "Lactancia prolongada (Días en leche: \(days))"
        }
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack(spacing: 0) {
                Image(systemName: "pawprint.fill")
                    .font(.system(size: 24))
                    .foregroundStyle(.white)
                    .frame(width: 48, height: 48)
                    .background(Color(hex: 0x17612D), in: RoundedRectangle(cornerRadius: 12))
                VStack(alignment: .leading, spacing: 1) {
                    Text(cow.map { "#\($0.earTag) - \($0.name?.isEmpty == false ? $0.name! : "Vaca")" } ?? "Ficha de la vaca")
                        .font(.system(size: 18, weight: .bold))
                        .foregroundStyle(CT.textHeading)
                    Text("Identificación / arete: \(cow?.earTag ?? "")")
                        .font(.system(size: 11, weight: .semibold))
                        .foregroundStyle(Color(hex: 0x485448))
                }
                .padding(.leading, 12)
                .padding(.trailing, 7)
                Spacer(minLength: 0)
                Text("Activa")
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundStyle(CT.textHeading)
                    .padding(.horizontal, 10)
                    .padding(.vertical, 5)
                    .background(Color(hex: 0xE7EEFD), in: RoundedRectangle(cornerRadius: 11))
            }
            Rectangle().fill(Color(hex: 0xE6ECE5)).frame(height: 1)
                .padding(.vertical, 16)
            HStack(alignment: .top, spacing: 12) {
                VStack(alignment: .leading, spacing: 4) {
                    Text("Raza").font(.system(size: 12)).foregroundStyle(CT.textMuted)
                    HStack(alignment: .top, spacing: 4) {
                        Image(systemName: "checkmark.seal").font(.system(size: 15)).foregroundStyle(CT.actionPrimary)
                        Text(cow?.breed?.isEmpty == false ? cow!.breed! : Cow.defaultBreed)
                            .font(.system(size: 14, weight: .semibold))
                            .foregroundStyle(CT.textHeading)
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                VStack(alignment: .leading, spacing: 4) {
                    Text("Corral Asignado").font(.system(size: 12)).foregroundStyle(CT.textMuted)
                    Text(cow?.corralName ?? "Sin corral asignado")
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundStyle(CT.textHeading)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
            }
            Text("Estado Reproductivo y Productivo")
                .font(.system(size: 12))
                .foregroundStyle(CT.textMuted)
                .padding(.top, 23)
            HStack(alignment: .top, spacing: 6) {
                Image(systemName: "drop")
                    .font(.system(size: 16))
                    .foregroundStyle(Color(hex: 0x008457))
                Text(lactationText)
                    .font(.system(size: 14))
                    .foregroundStyle(CT.textHeading)
            }
            .padding(.top, 6)
        }
        .padding(16)
        .background(CT.surface, in: RoundedRectangle(cornerRadius: 16))
        .overlay(RoundedRectangle(cornerRadius: 16).strokeBorder(Color(hex: 0xD9E2D8), lineWidth: 1))
    }
}
