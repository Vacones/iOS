//
//  CowFormSheet.swift
//  Vacones-AI
//
//  Created by Ximena Perez Escalante on 01/12/26.
//

import SwiftUI

/// Hoja "Registrar vaca" / "Editar vaca":
/// Identificación, Datos físicos y Ubicación y notas.
struct CowFormSheet: View {
    private typealias CT = ColorTokens

    var corrals: [Corral]
    var initialCow: Cow? = nil
    var isSaving = false
    var errorMessage: String? = nil
    /// Guarda; si devuelve `true` la hoja se cierra.
    var onSave: (CowForm) async -> Bool
    /// Crea un corral nuevo y devuelve su id (opcional).
    var onCreateCorral: ((String) async -> String?)? = nil

    @Environment(\.dismiss) private var dismiss
    @State private var form = CowForm()
    @State private var localError: String?
    @State private var isNamingCorral = false
    @State private var newCorralName = ""

    private let sectionBorder = Color(hex: 0xDDE7DD)

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                HStack(spacing: 12) {
                    Image(systemName: "pawprint.fill")
                        .font(.system(size: 24))
                        .foregroundStyle(.white)
                        .frame(width: 47, height: 47)
                        .background(CT.actionPrimary, in: RoundedRectangle(cornerRadius: 12))
                    VStack(alignment: .leading, spacing: 1) {
                        Text(initialCow == nil ? "Registrar vaca" : "Editar vaca")
                            .font(.system(size: 21, weight: .bold))
                            .foregroundStyle(CT.textHeading)
                        Text(initialCow.map { "Actualiza la ficha de \($0.displayName)" }
                             ?? "Agrégala a tu ganado para darle seguimiento")
                            .font(.system(size: 12))
                            .foregroundStyle(CT.textMuted)
                    }
                }
                .padding(.top, 8)

                section("Identificación") {
                    FormTextField(label: "Arete o número *", prompt: "Ej. MX-104", text: $form.earTag)
                        .textInputAutocapitalization(.characters)
                    FormTextField(label: "Nombre (opcional)", prompt: "Ej. Margarita", text: $form.name)
                        .textInputAutocapitalization(.words)
                        .padding(.top, 10)
                    Text("Raza")
                        .font(.system(size: 11))
                        .foregroundStyle(CT.textMuted)
                        .padding(.top, 13)
                    Text(initialCow?.breed ?? Cow.defaultBreed)
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundStyle(CT.textHeading)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(.horizontal, 12)
                        .padding(.vertical, 11)
                        .background(Color(hex: 0xEAF5ED), in: RoundedRectangle(cornerRadius: 9))
                        .padding(.top, 5)
                }
                .padding(.top, 20)

                section("Datos físicos") {
                    Text("La edad se calcula con la fecha de nacimiento.")
                        .font(.system(size: 11))
                        .foregroundStyle(CT.textMuted)
                        .padding(.bottom, 10)
                    FormTextField(label: "Fecha de nacimiento (opcional)", prompt: "AAAA-MM-DD",
                                  text: $form.birthDate, keyboard: .numbersAndPunctuation)
                    FormTextField(label: "Peso actual en kg (opcional)", prompt: "Ej. 480.5",
                                  text: $form.weight, keyboard: .decimalPad)
                        .padding(.top, 10)
                    FormTextField(label: "Fecha del pesaje (opcional)", prompt: "AAAA-MM-DD",
                                  text: $form.weightMeasuredOn, keyboard: .numbersAndPunctuation)
                        .padding(.top, 10)
                }
                .padding(.top, 13)

                section("Ubicación y notas") {
                    Text("Corral (opcional)")
                        .font(.system(size: 11))
                        .foregroundStyle(CT.textMuted)
                    Menu {
                        Button("Sin corral asignado") { form.corralId = nil }
                        ForEach(corrals) { corral in
                            Button(corral.name) { form.corralId = corral.id }
                        }
                        if onCreateCorral != nil {
                            Button("+ Crear corral nuevo") {
                                newCorralName = ""
                                isNamingCorral = true
                            }
                        }
                    } label: {
                        HStack {
                            Text(corrals.first { $0.id == form.corralId }?.name ?? "Sin corral asignado")
                                .font(.system(size: 13))
                                .foregroundStyle(CT.textHeading)
                            Spacer()
                            Image(systemName: "chevron.down")
                                .font(.system(size: 13, weight: .semibold))
                                .foregroundStyle(CT.actionPrimary)
                        }
                        .padding(.horizontal, 12)
                        .padding(.vertical, 13)
                        .overlay(RoundedRectangle(cornerRadius: 9).strokeBorder(Color(hex: 0xD5DED6), lineWidth: 1))
                        .contentShape(Rectangle())
                    }
                    .padding(.top, 6)
                    FormTextField(label: "Notas (opcional)", prompt: "Información útil para el seguimiento",
                                  text: $form.notes, axis: .vertical)
                        .padding(.top, 10)
                }
                .padding(.top, 13)

                if let error = localError ?? errorMessage {
                    Text(error)
                        .font(.system(size: 12))
                        .foregroundStyle(ColorPrimitives.errorRed)
                        .padding(.top, 12)
                }

                Button {
                    save()
                } label: {
                    Text(isSaving ? "Guardando…" : (initialCow == nil ? "Registrar vaca" : "Guardar cambios"))
                }
                .buttonStyle(PrimaryButtonStyle(height: 51, cornerRadius: 26))
                .disabled(isSaving || Validation.trimmed(form.earTag).isEmpty)
                .padding(.top, 19)

                Button("Cancelar") { dismiss() }
                    .buttonStyle(.vaconesOutlined)
                    .disabled(isSaving)
                    .padding(.top, 7)
            }
            .padding(.horizontal, 20)
            .padding(.top, 20)
            .padding(.bottom, 28)
        }
        .scrollDismissesKeyboard(.interactively)
        .background(Color(hex: 0xF8FAF8).ignoresSafeArea())
        .presentationDetents([.large])
        .presentationDragIndicator(.visible)
        .interactiveDismissDisabled(isSaving)
        .onAppear {
            if let initialCow { form = CowForm(cow: initialCow) }
        }
        .alert("Nuevo corral", isPresented: $isNamingCorral) {
            TextField("Ej. Corral 2", text: $newCorralName)
            Button("Crear") {
                Task {
                    if let id = await onCreateCorral?(newCorralName) { form.corralId = id }
                }
            }
            Button("Cancelar", role: .cancel) {}
        } message: {
            Text("Usa un nombre que tu equipo reconozca en el rancho.")
        }
    }

    private func section<Content: View>(_ title: String, @ViewBuilder content: () -> Content) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            Text(title)
                .font(.system(size: 12, weight: .bold))
                .foregroundStyle(CT.actionPrimary)
                .padding(.bottom, 10)
            content()
        }
        .cardStyle(padding: 15, cornerRadius: 16, border: sectionBorder)
    }

    private func save() {
        localError = form.validationError
        guard localError == nil else { return }
        Task {
            if await onSave(form) { dismiss() }
        }
    }
}

#Preview {
    CowFormSheet(corrals: [], onSave: { _ in true })
}
