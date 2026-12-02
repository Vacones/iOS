//
//  CowPhotoBox.swift
//  Vacones-AI
//
//  Created by Ximena Perez Escalante on 01/12/26.
//

import SwiftUI

/// Foto de la vaca (primera foto de su último análisis) o, si no tiene, el ícono de vaca
struct CowPhotoBox: View {
    private typealias CT = ColorTokens

    var ranchId: String?
    var cowId: String
    var size: CGFloat = 59
    var height: CGFloat? = nil
    var cornerRadius: CGFloat = 10
    /// Tamaño del ícono de respaldo.
    var iconSize: CGFloat? = nil
    var iconTint: Color = ColorTokens.actionPrimary
    /// Muestra la etiqueta "Sin foto" en la esquina (Mi Ganado).
    var showsNoPhotoLabel = false
    var gradient: [Color] = [Color(hex: 0xE4F1E6), Color(hex: 0xBED9C5)]

    @State private var photo: UIImage?

    private var shown: UIImage? { photo ?? CowPhotoStore.shared.cached(cowId: cowId) }

    var body: some View {
        ZStack {
            LinearGradient(colors: gradient, startPoint: .top, endPoint: .bottom)
            if let shown {
                Image(uiImage: shown)
                    .resizable()
                    .scaledToFill()
            } else {
                Image("NavCow")
                    .renderingMode(.template)
                    .resizable()
                    .scaledToFit()
                    .foregroundStyle(iconTint)
                    .frame(width: iconSize ?? size * 0.6, height: iconSize ?? size * 0.6)
                if showsNoPhotoLabel {
                    Text("Sin foto")
                        .font(.system(size: 8, weight: .bold))
                        .foregroundStyle(CT.actionPrimary)
                        .padding(.horizontal, 5)
                        .padding(.vertical, 3)
                        .background(.white.opacity(0.9),
                                    in: UnevenRoundedRectangle(topLeadingRadius: 7))
                        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .bottomTrailing)
                }
            }
        }
        .frame(width: height == nil ? size : nil, height: height ?? size)
        .frame(maxWidth: height == nil ? nil : .infinity)
        .clipShape(RoundedRectangle(cornerRadius: cornerRadius))
        .accessibilityLabel(shown == nil ? "Vaca sin foto" : "Foto de la vaca")
        .task(id: cowId) {
            guard let ranchId else { return }
            photo = await CowPhotoStore.shared.image(ranchId: ranchId, cowId: cowId)
        }
    }
}

#Preview {
    HStack {
        CowPhotoBox(ranchId: nil, cowId: "1")
        CowPhotoBox(ranchId: nil, cowId: "2", size: 77, cornerRadius: 11, showsNoPhotoLabel: true)
    }
}
