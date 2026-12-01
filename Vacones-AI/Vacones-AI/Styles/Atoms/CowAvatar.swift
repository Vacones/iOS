//
//  CowAvatar.swift
//  Vacones-AI
//
//  Created by Ximena Perez Escalante on 23/11/26.
//

import SwiftUI

/// Foto de la vaca
/// Con `ranchId` y `cowId` descarga la foto del último análisis; si no hay
/// foto (o mientras carga) muestra el marcador con el ícono de la vaca.
struct CowAvatar: View {
    private typealias CT = ColorTokens

    var image: UIImage? = nil
    var size: CGFloat = 48
    var tagOverlay: String? = nil
    var ranchId: String? = nil
    var cowId: String? = nil

    @State private var remoteImage: UIImage? = nil

    private var shownImage: UIImage? {
        image ?? remoteImage ?? cowId.flatMap { CowPhotoStore.shared.cached(cowId: $0) }
    }

    var body: some View {
        ZStack(alignment: .bottomTrailing) {
            Group {
                if let image = shownImage {
                    Image(uiImage: image)
                        .resizable()
                        .scaledToFill()
                } else {
                    Image(systemName: "pawprint.fill")
                        .font(.system(size: size * 0.38))
                        .foregroundStyle(CT.textBrand.opacity(0.55))
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                        .background(CT.surfaceSunken)
                }
            }
            .frame(width: size, height: size)
            .clipped()

            if let tagOverlay {
                Text(tagOverlay)
                    .font(Typography.micro)
                    .foregroundStyle(CT.textBrandStrong)
                    .padding(.horizontal, Spacing.xs)
                    .background(.white.opacity(0.9), in: RoundedRectangle(cornerRadius: Radius.xs))
                    .padding(Spacing.xs)
            }
        }
        .clipShape(RoundedRectangle(cornerRadius: Radius.lg))
        .overlay(RoundedRectangle(cornerRadius: Radius.lg).stroke(CT.borderSubtle, lineWidth: 1))
        .task(id: cowId) {
            guard image == nil, let ranchId, let cowId else { return }
            remoteImage = await CowPhotoStore.shared.image(ranchId: ranchId, cowId: cowId)
        }
    }
}

#Preview {
    HStack {
        CowAvatar()
        CowAvatar(size: 80, tagOverlay: "#104")
    }
}
