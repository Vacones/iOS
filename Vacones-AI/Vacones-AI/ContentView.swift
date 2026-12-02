//
//  ContentView.swift
//  Vacones-AI
//
//  Created by Ximena Perez Escalante on 22/11/26.
//

import SwiftUI

/// Raíz de la app
/// tutorial la primera vez → Iniciar Sesión / Crear cuenta → Configura tu rancho si la
/// cuenta no tiene rancho → Inicio con las cinco pestañas del rancho activo.
struct ContentView: View {
    private typealias CT = ColorTokens

    @State private var loginViewModel = LoginViewModel()
    @State private var session = AppSession()
    @State private var navigator = MainNavigator()
    @State private var isShowingSignUp = false
    @AppStorage("tutorialSeen") private var tutorialSeen = false

    var body: some View {
        Group {
            if !loginViewModel.isAuthenticated {
                if !tutorialSeen {
                    TutorialView { tutorialSeen = true }
                } else if isShowingSignUp {
                    SignUpView(onRegistered: {
                        isShowingSignUp = false
                        UserDefaults.standard.set(true, forKey: LoginViewModel.rememberKey)
                        Task { await loginViewModel.restoreSession() }
                    }, onLogin: { isShowingSignUp = false })
                } else {
                    LoginView(viewModel: loginViewModel, onSignUp: { isShowingSignUp = true })
                }
            } else if !session.hasLoaded {
                loadingGate
            } else if !session.hasRanch {
                SetupView(userEmail: loginViewModel.user?.email ?? "",
                          onFinish: { ranch, cow in finishSetup(ranch: ranch, analyze: cow) },
                          onLogout: logout,
                          onJoined: { ranchId in Task { await session.didJoin(ranchId: ranchId) } })
            } else if let ranch = session.selectedRanch {
                MainTabView(ranch: ranch, onLogout: logout)
                    .id(ranch.id)
            }
        }
        .environment(session)
        .environment(navigator)
        .animation(.default, value: loginViewModel.isAuthenticated)
        .animation(.default, value: session.hasRanch)
        .animation(.default, value: isShowingSignUp)
        .animation(.default, value: tutorialSeen)
        .task { await loginViewModel.restoreSession() }
        .task(id: loginViewModel.isAuthenticated) {
            if loginViewModel.isAuthenticated {
                await session.load()
            } else {
                session.reset()
            }
        }
    }

    /// Mientras se revisa la sesión y se cargan los ranchos (la pantalla "gate" de Android).
    private var loadingGate: some View {
        VStack(spacing: Spacing.md) {
            if let error = session.errorMessage {
                Text(error)
                    .font(.system(size: 13))
                    .foregroundStyle(CT.textHeading)
                    .multilineTextAlignment(.center)
                Button("Reintentar") { Task { await session.load() } }
                    .buttonStyle(PrimaryButtonStyle(fullWidth: false, height: 40, cornerRadius: 20,
                                                    font: .system(size: 14, weight: .medium)))
                Button("Cerrar sesión", action: logout)
                    .font(.system(size: 13))
                    .foregroundStyle(CT.textMuted)
            } else {
                ProgressView().tint(CT.actionPrimary).controlSize(.large)
            }
        }
        .padding(Spacing.xl)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(CT.background.ignoresSafeArea())
    }

    private func finishSetup(ranch: Ranch?, analyze cow: Cow?) {
        Task {
            if loginViewModel.needsOnboarding { await loginViewModel.finishOnboarding() }
            navigator.selection = .home
            if let cow { navigator.scan(cow) }
            await session.didJoin(ranchId: ranch?.id)
        }
    }

    private func logout() {
        navigator.selection = .home
        navigator.pendingScanCow = nil
        navigator.pendingNewCow = false
        loginViewModel.logout()
    }
}

#Preview {
    ContentView()
}
