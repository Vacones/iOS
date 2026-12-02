//
//  EditProfileSheet.swift
//  Vacones-AI
//
//  Created by Ximena Perez Escalante on 26/11/26.
//

import SwiftUI

/// Formulario para editar nombre y correo; lo usan Ajustes y la pantalla de perfil.
struct EditProfileSheet: View {
    @Bindable var viewModel: ProfileViewModel

    var body: some View {
        FormSheetTemplate(title: "Editar perfil", canSave: viewModel.canSaveProfile,
                          isSaving: viewModel.isSaving, errorMessage: viewModel.errorMessage,
                          onSave: { await viewModel.saveProfile() }) {
            FormTextField(label: "Nombre completo", text: $viewModel.draftName)
            FormTextField(label: "Correo", text: $viewModel.draftEmail, keyboard: .emailAddress)
                .textInputAutocapitalization(.never)
        }
    }
}
