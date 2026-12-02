//
//  LoginView.swift
//  Vacones-AI
//
//  Created by Ximena Perez Escalante on 22/11/26.
//

import SwiftUI

/// Iniciar Sesión
/// "Recordar sesión", botón verde oscuro y el enlace a crear una cuenta.
struct LoginView: View {
    private typealias CT = ColorTokens

    @Bindable var viewModel: LoginViewModel
    var onSignUp: () -> Void = {}

    var body: some View {
        AuthTemplate {
            FormTextField(label: "Correo Electrónico", prompt: "veterinario@ranchoelroble.com",
                          text: $viewModel.email, keyboard: .emailAddress, systemImage: "envelope",
                          labelFont: .system(size: 14, weight: .semibold))
                .textInputAutocapitalization(.never)
                .autocorrectionDisabled()
                .textContentType(.username)
            FormTextField(label: "Contraseña", prompt: "Ingresa tu contraseña",
                          text: $viewModel.password, isSecure: true, systemImage: "lock",
                          labelFont: .system(size: 14, weight: .semibold))
                .textContentType(.password)
                .onSubmit(submit)
                .padding(.top, 20)

            Button {
                viewModel.rememberSession.toggle()
            } label: {
                HStack(spacing: 12) {
                    Image(systemName: viewModel.rememberSession ? "checkmark.square.fill" : "square")
                        .font(.system(size: 20))
                        .foregroundStyle(viewModel.rememberSession ? CT.actionPrimary : CT.textMuted)
                    Text("Recordar sesión en este dispositivo")
                        .font(.system(size: 13))
                        .foregroundStyle(CT.textHeading)
                }
                .padding(.vertical, 10)
            }
            .buttonStyle(.plain)
            .padding(.top, 8)
            .accessibilityAddTraits(viewModel.rememberSession ? .isSelected : [])

            if let error = viewModel.errorMessage {
                Text(error)
                    .font(.system(size: 13))
                    .foregroundStyle(Color(hex: 0xB3261E))
                    .padding(.top, 6)
            }

            Button(action: submit) {
                if viewModel.isLoading {
                    ProgressView().tint(.white)
                } else {
                    HStack(spacing: 12) {
                        Text("Iniciar Sesión")
                        Image(systemName: "arrow.right")
                            .font(.system(size: 15, weight: .semibold))
                    }
                }
            }
            .buttonStyle(.vaconesLogin)
            .disabled(viewModel.isLoading)
            .padding(.top, 22)
        } footer: {
            VStack(spacing: 0) {
                Rectangle().fill(CT.borderDefault).frame(height: 1)
                Text("¿No tienes cuenta?")
                    .font(.system(size: 13))
                    .foregroundStyle(CT.textMuted)
                    .padding(.top, 18)
                Button("Crear una cuenta", action: onSignUp)
                    .font(.system(size: 14, weight: .bold))
                    .foregroundStyle(CT.actionPrimary)
                    .padding(.vertical, 10)
            }
        }
    }

    private func submit() {
        guard viewModel.canSubmit else { return }
        Task { await viewModel.login() }
    }
}

#Preview {
    LoginView(viewModel: LoginViewModel())
}
