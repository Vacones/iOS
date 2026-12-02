//
//  TutorialView.swift
//  Vacones-AI
//
//  Created by Ximena Perez Escalante on 01/12/26.
//

import SwiftUI

/// Tutorial de 4 páginas que se ve la primera vez que se abre la app
/// (y desde Ajustes > Ver tutorial)
struct TutorialView: View {
    private typealias CT = ColorTokens

    var onFinish: () -> Void

    private struct Page {
        let systemImage: String
        let title: String
        let body: String
        let tips: [String]
    }

    private let pages: [Page] = [
        Page(systemImage: "pawprint.fill", title: "Condición corporal con tres fotos",
             body: "Vacones estima el BCS de cada vaca a partir de tres fotos traseras y lo guarda en su ficha.",
             tips: ["El resultado va de 2.25 a 3.75 en pasos de 0.25.",
                    "Puedes tomar las fotos con la cámara o elegirlas de la galería.",
                    "Cada análisis queda en el historial de la vaca."]),
        Page(systemImage: "asset:CaetecTractor", title: "Primero organiza tu rancho",
             body: "Todo se guarda dentro de un rancho, así tu equipo ve las mismas vacas.",
             tips: ["Crea tu rancho, o únete al de tu equipo con el código que te compartan.",
                    "Agrega tus corrales para ubicar a cada vaca.",
                    "Registra cada vaca con su número de arete."]),
        Page(systemImage: "camera", title: "Cómo tomar las fotos",
             body: "La foto es lo que más cambia el resultado. Tómala siempre de la misma forma.",
             tips: ["Párate detrás de la vaca y encuadra toda la grupa, de la cadera a la cola.",
                    "Busca luz pareja y evita sombras fuertes, lodo u objetos enfrente.",
                    "Toma tres fotos de la misma vaca. La app promedia las tres."]),
        Page(systemImage: "chart.line.uptrend.xyaxis", title: "Cómo leer el resultado",
             body: "Verás el BCS estimado y un margen de más o menos 0.25 puntos.",
             tips: ["Una vaca con BCS de 2.75 o menos se marca como flaca para que la revises.",
                    "Pulsa Guardar en ficha para que el resultado cuente en su historial.",
                    "Es una herramienta de apoyo y no sustituye la valoración del veterinario."])
    ]

    @State private var index = 0

    private var isLast: Bool { index == pages.count - 1 }

    var body: some View {
        VStack(spacing: 0) {
            HStack {
                Text("VACONES AI")
                    .font(.system(size: 15, weight: .black))
                    .foregroundStyle(CT.textHeading)
                Spacer()
                if !isLast {
                    Button("Omitir", action: onFinish)
                        .font(.system(size: 14, weight: .medium))
                        .foregroundStyle(CT.textMuted)
                }
            }
            .frame(height: 44)

            TabView(selection: $index) {
                ForEach(pages.indices, id: \.self) { i in
                    pageContent(pages[i]).tag(i)
                }
            }
            .tabViewStyle(.page(indexDisplayMode: .never))

            HStack(spacing: 8) {
                ForEach(pages.indices, id: \.self) { i in
                    Circle()
                        .fill(i == index ? CT.actionPrimary : CT.borderDefault)
                        .frame(width: i == index ? 10 : 8, height: i == index ? 10 : 8)
                }
            }
            .padding(.vertical, 14)

            Button {
                if isLast { onFinish() } else { withAnimation { index += 1 } }
            } label: {
                Text(isLast ? "Comenzar" : "Siguiente")
            }
            .buttonStyle(.vaconesPrimary)
        }
        .padding(.horizontal, 22)
        .padding(.vertical, Spacing.lg)
        .background(CT.background.ignoresSafeArea())
    }

    private func pageContent(_ page: Page) -> some View {
        ScrollView {
            VStack(spacing: 0) {
                PageIcon(name: page.systemImage, size: 48)
                    .foregroundStyle(CT.actionPrimary)
                    .frame(width: 96, height: 96)
                    .background(CT.surfaceBrand, in: Circle())
                Text(page.title)
                    .font(.system(size: 23, weight: .bold))
                    .foregroundStyle(CT.textHeading)
                    .multilineTextAlignment(.center)
                    .padding(.top, 26)
                Text(page.body)
                    .font(.system(size: 14))
                    .foregroundStyle(CT.textMuted)
                    .multilineTextAlignment(.center)
                    .lineSpacing(3)
                    .padding(.top, 10)
                VStack(alignment: .leading, spacing: 12) {
                    ForEach(Array(page.tips.enumerated()), id: \.offset) { i, tip in
                        HStack(alignment: .top, spacing: 10) {
                            Text("\(i + 1)")
                                .font(.system(size: 12, weight: .bold))
                                .foregroundStyle(.white)
                                .frame(width: 24, height: 24)
                                .background(CT.actionPrimary, in: Circle())
                            Text(tip)
                                .font(.system(size: 13))
                                .foregroundStyle(CT.textHeading)
                                .lineSpacing(2)
                                .frame(maxWidth: .infinity, alignment: .leading)
                        }
                    }
                }
                .padding(16)
                .background(CT.surface, in: RoundedRectangle(cornerRadius: 16))
                .padding(.top, 24)
            }
            .padding(.top, 24)
        }
        .scrollIndicators(.hidden)
    }
}

/// Ícono SF Symbols o, con el prefijo `asset:`, una imagen de Assets pintada como plantilla.
struct PageIcon: View {
    var name: String
    var size: CGFloat

    var body: some View {
        if name.hasPrefix("asset:") {
            Image(String(name.dropFirst(6)))
                .renderingMode(.template)
                .resizable()
                .scaledToFit()
                .frame(width: size, height: size)
        } else {
            Image(systemName: name)
                .font(.system(size: size * 0.9))
        }
    }
}

#Preview {
    TutorialView {}
}
