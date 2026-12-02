//
//  SignUpView.swift
//  Vacones-AI
//
//  Created by Ximena Perez Escalante on 22/11/26.
//

import SwiftUI

/// Crear cuenta. Al registrarse el backend
/// deja la sesión iniciada y se llama a `onRegistered`.
struct SignUpView: View {
    private typealias CT = ColorTokens

    var onRegistered: () -> Void = {}
    var onLogin: () -> Void = {}

    @State private var viewModel = SignUpViewModel()

    init(onRegistered: @escaping () -> Void = {}, onLogin: @escaping () -> Void = {}) {
        self.onRegistered = onRegistered
        self.onLogin = onLogin
    }

    var body: some View {
        GeometryReader { geo in
            ScrollView {
                VStack(spacing: 0) {
                    BrandHeader()
                    Text("Crear cuenta")
                        .font(.system(size: 21, weight: .bold))
                        .foregroundStyle(CT.textHeading)
                        .padding(.top, 22)
                    Text("Después vas a crear tu rancho o unirte al de tu equipo.")
                        .font(.system(size: 12))
                        .foregroundStyle(CT.textMuted)
                        .multilineTextAlignment(.center)

                    VStack(alignment: .leading, spacing: 10) {
                        FormTextField(label: "Nombre completo", text: $viewModel.fullName)
                            .textContentType(.name)
                            .textInputAutocapitalization(.words)
                        FormTextField(label: "Correo electrónico", text: $viewModel.email, keyboard: .emailAddress)
                            .textInputAutocapitalization(.never)
                            .autocorrectionDisabled()
                            .textContentType(.username)
                        FormTextField(label: "Contraseña", text: $viewModel.password, isSecure: true,
                                      hint: viewModel.password.isEmpty ? nil : viewModel.passwordHint,
                                      supportingText: "Al menos \(APIConfig.passwordMinLength) caracteres")
                            .textContentType(.newPassword)
                        FormTextField(label: "Repite la contraseña", text: $viewModel.confirmPassword,
                                      isSecure: true, hint: confirmHint)
                            .textContentType(.newPassword)
                    }
                    .padding(.top, 18)

                    if let error = viewModel.errorMessage {
                        Text(error)
                            .font(.system(size: 12))
                            .foregroundStyle(ColorPrimitives.errorRed)
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .padding(.top, 12)
                    }

                    Button {
                        Task { await viewModel.signUp() }
                    } label: {
                        Text(viewModel.isLoading ? "Creando cuenta…" : "Crear cuenta")
                    }
                    .buttonStyle(.vaconesPrimary)
                    .disabled(!viewModel.canSubmit)
                    .padding(.top, 18)

                    Button("Ya tengo cuenta, iniciar sesión", action: onLogin)
                        .font(.system(size: 14, weight: .medium))
                        .foregroundStyle(CT.actionPrimary)
                        .disabled(viewModel.isLoading)
                        .padding(.vertical, 10)
                        .padding(.top, 8)
                }
                .padding(.horizontal, 22)
                .padding(.vertical, 28)
                .frame(minHeight: geo.size.height)
            }
            .scrollDismissesKeyboard(.interactively)
        }
        .background(CT.background.ignoresSafeArea())
        .onChange(of: viewModel.isRegistered) { _, registered in
            if registered { onRegistered() }
        }
    }

    private var confirmHint: String? {
        guard !viewModel.confirmPassword.isEmpty, viewModel.confirmPassword != viewModel.password else { return nil }
        return "Las contraseñas no coinciden"
    }
}

#Preview {
    SignUpView()
}
