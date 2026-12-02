//
//  CowHeroCard.swift
//  Vacones-AI
//
//  Created by Ximena Perez Escalante on 23/11/26.
//

import SwiftUI

/// Encabezado de la ficha: foto con estado y arete encima, y la cuadrícula de datos.
struct CowHeroCard: View {
    private typealias CT = ColorTokens

    struct Fact: Identifiable {
        let systemImage: String
        let label: String
        let value: String
        var id: String { label }
    }

    var cow: Cow
    var facts: [Fact]
    var assignment: String?
    /// Rancho de la vaca, para descargar su foto.
    var ranchId: String? = nil

    @State private var photo: UIImage? = nil

    private var columns: [GridItem] { [GridItem(.flexible(), spacing: Spacing.sm), GridItem(.flexible(), spacing: Spacing.sm)] }

    var body: some View {
        VStack(spacing: 0) {
            ZStack {
                CT.surfaceSunken
                if let photo = photo ?? CowPhotoStore.shared.cached(cowId: cow.id) {
                    Image(uiImage: photo)
                        .resizable()
                        .scaledToFill()
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                        .clipped()
                } else {
                    Image(systemName: "pawprint.fill")
                        .font(.system(size: 64))
                        .foregroundStyle(CT.textBrand.opacity(0.25))
                }
                LinearGradient(colors: [.clear, .clear, Color(hex: 0x27313F, opacity: 0.7)],
                               startPoint: .top, endPoint: .bottom)
            }
            .frame(height: 224)
            .clipped()
            .task(id: cow.id) {
                guard let ranchId = ranchId ?? cow.ranchId else { return }
                photo = await CowPhotoStore.shared.image(ranchId: ranchId, cowId: cow.id)
            }
            .overlay(alignment: .topLeading) {
                HStack(spacing: 6) {
                    StatusCircle(color: cow.status == .active ? 0 : 4, size: 8)
                    Text(cow.status == .active ? "Activa" : "Archivada")
                        .font(Typography.caption)
                        .foregroundStyle(CT.textHeading)
                }
                .padding(.horizontal, 11)
                .padding(.vertical, 5)
                .background(.white.opacity(0.9), in: Capsule())
                .padding(Spacing.md)
            }
            .overlay(alignment: .topTrailing) {
                Label(cow.earTag, systemImage: "tag.fill")
                    .font(Typography.caption)
                    .foregroundStyle(.white)
                    .padding(.horizontal, 10)
                    .padding(.vertical, Spacing.xs)
                    .background(Color(hex: 0x27313F, opacity: 0.8), in: Capsule())
                    .padding(Spacing.md)
            }
            .overlay(alignment: .bottomLeading) {
                VStack(alignment: .leading, spacing: 0) {
                    Text("Arete oficial \(cow.earTag)")
                        .font(Typography.caption)
                        .textCase(.uppercase)
                        .foregroundStyle(.white.opacity(0.8))
                    Text(cow.displayName)
                        .font(.system(size: 24, weight: .bold))
                        .foregroundStyle(.white)
                }
                .padding(Spacing.md)
            }

            VStack(spacing: Spacing.sm) {
                LazyVGrid(columns: columns, spacing: Spacing.sm) {
                    ForEach(facts) { fact in
                        InfoTile(systemImage: fact.systemImage, label: fact.label, value: fact.value)
                    }
                }
                if let assignment {
                    HStack {
                        Label("Asignación", systemImage: "square.grid.2x2")
                            .font(Typography.caption)
                            .foregroundStyle(CT.textSecondary)
                        Spacer()
                        Text(assignment)
                            .font(Typography.bodyStrong)
                            .foregroundStyle(CT.textHeading)
                    }
                    .padding(11)
                    .background(CT.surfaceMuted, in: RoundedRectangle(cornerRadius: Radius.md))
                    .overlay(RoundedRectangle(cornerRadius: Radius.md).stroke(CT.borderSubtle, lineWidth: 1))
                }
            }
            .padding(Spacing.lg)
        }
        .background(CT.surface)
        .clipShape(RoundedRectangle(cornerRadius: Radius.lg))
        .overlay(RoundedRectangle(cornerRadius: Radius.lg).stroke(ColorPrimitives.gray200, lineWidth: 1))
        .shadow(color: .black.opacity(0.05), radius: 1, y: 1)
    }
}
