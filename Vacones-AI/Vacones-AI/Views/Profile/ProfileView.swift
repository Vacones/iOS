//
//  ProfileView.swift
//  Vacones-AI
//
//  Created by Ximena Perez Escalante on 23/11/26.
//

import SwiftUI

/// Ajustes: establo activo y Mi rancho,
/// seguridad, invitaciones, ayuda (guía de captura y tutorial) y cerrar sesión.
struct ProfileView: View {
    private typealias CT = ColorTokens

    private enum Destination: Hashable { case ranch, invitations }

    var onLogout: () -> Void = {}

    @Environment(MainNavigator.self) private var navigator
    @Environment(AppSession.self) private var session
    @State private var viewModel: ProfileViewModel
    @State private var isChangingPassword = false
    @State private var isShowingGuide = false
    @State private var isShowingTutorial = false
    @State private var confirmLogout = false
    @State private var isShowingPrivacy = false

    init(ranch: Ranch, onLogout: @escaping () -> Void = {}) {
        _viewModel = State(initialValue: ProfileViewModel(ranch: ranch))
        self.onLogout = onLogout
    }

    var body: some View {
        VStack(spacing: 0) {
            BackTitleBar(title: "Configuración del Sistema", subtitle: "VACONES AI · CAETEC",
                         onBack: navigator.goHome) {
                Button(action: navigator.goHome) {
                    Image(systemName: "xmark")
                        .font(.system(size: 18, weight: .medium))
                        .foregroundStyle(CT.textHeading)
                }
                .accessibilityLabel("Cerrar Ajustes")
            }
            ScrollView {
                VStack(spacing: 15) {
                    ranchCard
                    securityCard
                    invitationsCard
                    helpCard
                }
                .padding(.horizontal, 17)
                .padding(.vertical, 18)
            }
        }
        .background(CT.backgroundCool.ignoresSafeArea())
        .toolbar(.hidden, for: .navigationBar)
        .navigationDestination(for: Destination.self) { destination in
            switch destination {
            case .ranch:
                RanchView()
                    .hidesBottomBar()
            case .invitations:
                InvitationsView(onAccepted: { ranchId in
                    navigator.goHome()
                    Task { await session.didJoin(ranchId: ranchId) }
                })
                .hidesBottomBar()
            }
        }
        .task { await viewModel.load() }
        .sheet(isPresented: $isChangingPassword) { changePasswordSheet }
        .alert("Guía de captura", isPresented: $isShowingGuide) {
            Button("Entendido") {}
        } message: {
            Text(CaptureGuide.text)
        }
        .sheet(isPresented: $isShowingPrivacy) { PrivacyNoticeView() }
        .fullScreenCover(isPresented: $isShowingTutorial) {
            TutorialView { isShowingTutorial = false }
        }
        .alert("Cerrar sesión", isPresented: $confirmLogout) {
            Button("Cancelar", role: .cancel) {}
            Button("Cerrar sesión", role: .destructive) {
                viewModel.logout()
                onLogout()
            }
        } message: {
            Text("¿Quieres salir de tu cuenta en este dispositivo?")
        }
    }

    // MARK: Secciones

    private var ranchCard: some View {
        SettingsSectionCard {
            HStack(spacing: 10) {
                Image("CaetecTractor")
                    .resizable()
                    .scaledToFit()
                    .frame(width: 24, height: 24)
                    .frame(width: 39, height: 39)
                    .background(CT.surfaceIcon, in: RoundedRectangle(cornerRadius: 8))
                VStack(alignment: .leading, spacing: 0) {
                    Text("ESTABLO ACTIVO")
                        .font(.system(size: 9, weight: .bold))
                        .foregroundStyle(CT.textMuted)
                    Text(viewModel.ranch.name)
                        .font(.system(size: 14, weight: .bold))
                        .foregroundStyle(CT.textHeading)
                }
                Spacer()
            }
            NavigationLink(value: Destination.ranch) {
                SettingsRow(systemImage: "person.3", title: "Mi rancho", subtitle: "Corrales y miembros de tu equipo")
            }
            .buttonStyle(.plain)
            .padding(.top, 12)
        }
    }

    private var securityCard: some View {
        SettingsSectionCard {
            SettingsSectionTitle(systemImage: "lock", title: "Seguridad y Cuenta")
            Button {
                isChangingPassword = true
            } label: {
                SettingsRow(systemImage: "lock", title: "Cambiar contraseña del sistema",
                            subtitle: "Actualiza tu clave de acceso")
            }
            .buttonStyle(.plain)
            .padding(.top, 13)
            if let success = viewModel.successMessage, success.contains("Contraseña") {
                Text("Contraseña actualizada correctamente.")
                    .font(.system(size: 11))
                    .foregroundStyle(CT.actionPrimary)
                    .padding(.top, 9)
            }
        }
    }

    private var invitationsCard: some View {
        SettingsSectionCard {
            SettingsSectionTitle(systemImage: "person.badge.plus", title: "Invitaciones")
            NavigationLink(value: Destination.invitations) {
                SettingsRow(systemImage: "person.badge.plus", title: "Ver invitaciones",
                            subtitle: "Acepta o rechaza invitaciones; invita a tu equipo")
            }
            .buttonStyle(.plain)
            .padding(.top, 11)
        }
    }

    private var helpCard: some View {
        SettingsSectionCard {
            SettingsSectionTitle(systemImage: "questionmark.circle", title: "Ayuda")
            Button {
                isShowingGuide = true
            } label: {
                SettingsRow(systemImage: "questionmark.circle", title: "Guía de captura",
                            subtitle: "Paso a paso para tomar las fotos de las vacas")
            }
            .buttonStyle(.plain)
            .padding(.top, 13)
            Button {
                isShowingTutorial = true
            } label: {
                SettingsRow(systemImage: "graduationcap", title: "Ver tutorial", subtitle: "Repasa cómo funciona la app")
            }
            .buttonStyle(.plain)
            .padding(.top, 10)
            Button {
                isShowingPrivacy = true
            } label: {
                SettingsRow(systemImage: "lock.shield", title: "Aviso de privacidad",
                            subtitle: "Cómo tratamos tus datos y tus derechos ARCO")
            }
            .buttonStyle(.plain)
            .padding(.top, 10)
            LogoutRowButton { confirmLogout = true }
                .padding(.top, 12)
        }
    }

    private var changePasswordSheet: some View {
        FormSheetTemplate(title: "Cambiar contraseña", saveTitle: "Cambiar contraseña",
                          canSave: viewModel.canChangePassword,
                          isSaving: viewModel.isSaving, errorMessage: viewModel.errorMessage,
                          onSave: { await viewModel.changePassword() }) {
            Text("Usa al menos \(APIConfig.passwordMinLength) caracteres para tu nueva contraseña.")
                .font(.system(size: 12))
                .foregroundStyle(CT.textMuted)
            FormTextField(label: "Contraseña actual", text: $viewModel.currentPassword, isSecure: true)
            FormTextField(label: "Nueva contraseña", text: $viewModel.newPassword, isSecure: true)
            FormTextField(label: "Confirmar nueva contraseña", text: $viewModel.confirmPassword,
                          isSecure: true, hint: viewModel.passwordHint)
        }
    }
}
