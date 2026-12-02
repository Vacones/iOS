//
//  FormSheetTemplate.swift
//  Vacones-AI
//
//  Created by Ximena Perez Escalante on 23/11/26.
//

import SwiftUI

/// Plantilla de los formularios en hoja (registrar vaca, corral, miembro, parto...).
/// Cierra la hoja cuando `onSave` devuelve `true`.
struct FormSheetTemplate<Content: View>: View {
    private typealias CT = ColorTokens

    var title: String
    var saveTitle: String = "Guardar"
    var canSave = true
    var isSaving = false
    var errorMessage: String? = nil
    var onSave: () async -> Bool
    @ViewBuilder var content: () -> Content

    @Environment(\.dismiss) var dismiss

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: Spacing.lg) {
                    if let errorMessage {
                        ErrorBanner(message: errorMessage)
                    }
                    VStack(alignment: .leading, spacing: Spacing.lg) {
                        content()
                    }
                    .cardStyle(padding: 17)

                    Button {
                        Task { if await onSave() { dismiss() } }
                    } label: {
                        if isSaving {
                            ProgressView().tint(.white)
                        } else {
                            Text(saveTitle)
                        }
                    }
                    .buttonStyle(.vaconesPrimary)
                    .disabled(!canSave || isSaving)
                }
                .padding(Spacing.screen)
            }
            .background(CT.background.ignoresSafeArea())
            .navigationTitle(title)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancelar") { dismiss() }
                        .foregroundStyle(CT.textBrand)
                }
            }
        }
        .presentationDetents([.medium, .large])
    }
}

#Preview {
    FormSheetTemplate(title: "Nuevo corral", onSave: { true }) {
        FormTextField(label: "Nombre", prompt: "Corral 1", text: .constant(""))
    }
}
