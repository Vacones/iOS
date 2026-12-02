//
//  UserProfileView.swift
//  Vacones-AI
//
//  Created by Ximena Perez Escalante on 23/11/26.
//

import SwiftUI

/// Perfil: barra CAETEC con "Editar",
/// tarjeta de identidad, rendimiento del rancho y cerrar sesión.
/// Se abre con el ícono de perfil del encabezado de Inicio.
struct UserProfileView: View {
    private typealias CT = ColorTokens

    var onLogout: () -> Void = {}

    @Environment(MainNavigator.self) private var navigator
    @State private var viewModel: ProfileViewModel
    @State private var isEditing = false

    init(ranch: Ranch, onLogout: @escaping () -> Void = {}) {
        _viewModel = State(initialValue: ProfileViewModel(ranch: ranch))
        self.onLogout = onLogout
    }

    var body: some View {
        VStack(spacing: 0) {
            CaetecTopBar(onBrandTap: navigator.goHome) {
                TopBarEditButton {
                    guard viewModel.user != nil else { return }
                    viewModel.startEditing()
                    isEditing = true
                }
            }
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    if viewModel.isLoading && viewModel.user == nil {
                        ProgressView().tint(CT.actionPrimary).controlSize(.large)
                            .frame(maxWidth: .infinity, minHeight: 220)
                    } else if let error = viewModel.errorMessage, viewModel.user == nil {
                        Text(error).font(.system(size: 13)).foregroundStyle(CT.textHeading)
                        Button("Reintentar") { Task { await load() } }
                            .font(.system(size: 14, weight: .bold))
                            .foregroundStyle(CT.actionPrimary)
                            .padding(.vertical, 12)
                    } else if let user = viewModel.user {
                        ProfileIdentityCard(name: user.fullName, email: user.email,
                                            role: viewModel.ranch.role?.displayName, ranchName: viewModel.ranch.name)
                        HStack {
                            Text("Rendimiento VACONES AI")
                                .font(.system(size: 14, weight: .bold))
                                .foregroundStyle(CT.textHeading)
                            Spacer()
                            Text("Ciclo Actual \(String(Calendar.current.component(.year, from: .now)))")
                                .font(.system(size: 10, weight: .medium))
                                .foregroundStyle(CT.actionPrimary)
                        }
                        .padding(.top, 20)
                        HStack(spacing: 10) {
                            ProfileMetricCard(asset: "ProfileEye", value: metric(viewModel.dashboard?.activeCows),
                                              label: "Vacas Monitoreadas", highlighted: false)
                            ProfileMetricCard(asset: "ProfileDiagnostics",
                                              value: metric(viewModel.dashboard?.completedAnalyses),
                                              label: "Diagnósticos IA", highlighted: true)
                        }
                        .padding(.top, 11)
                        if let success = viewModel.successMessage {
                            Text(success).font(.system(size: 11)).foregroundStyle(CT.actionPrimary).padding(.top, 8)
                        }
                        LogoutRowButton(height: 48) {
                            viewModel.logout()
                            onLogout()
                        }
                        .padding(.top, 20)
                    }
                }
                .padding(.horizontal, 16)
                .padding(.top, 16)
                .padding(.bottom, 24)
            }
        }
        .background(Color(hex: 0xF4F6F4).ignoresSafeArea())
        .toolbar(.hidden, for: .navigationBar)
        .task { await load() }
        .sheet(isPresented: $isEditing) {
            EditProfileSheet(viewModel: viewModel)
        }
    }

    private func metric(_ value: Int?) -> String {
        value.map { $0.formatted(.number.locale(Locale(identifier: "es_MX"))) } ?? "—"
    }

    private func load() async {
        await viewModel.load()
        await viewModel.loadMetrics()
    }
}

/// Tarjeta de identidad
struct ProfileIdentityCard: View {
    private typealias CT = ColorTokens

    var name: String
    var email: String
    var role: String?
    var ranchName: String

    private var initials: String {
        let text = name.split(separator: " ").prefix(2).compactMap { $0.first.map { String($0).uppercased() } }.joined()
        return text.isEmpty ? "?" : text
    }

    var body: some View {
        VStack(spacing: 0) {
            Rectangle().fill(CT.actionPrimary).frame(height: 5)
            HStack(spacing: 13) {
                Text(initials)
                    .font(.system(size: 22, weight: .bold))
                    .foregroundStyle(CT.actionPrimary)
                    .frame(width: 64, height: 64)
                    .background(Color(hex: 0xE8F2EA), in: Circle())
                    .overlay(alignment: .bottomTrailing) {
                        Circle().fill(Color(hex: 0x37B46B))
                            .frame(width: 9, height: 9)
                            .padding(2)
                            .background(.white, in: Circle())
                    }
                VStack(alignment: .leading, spacing: 0) {
                    Text(name)
                        .font(.system(size: 17, weight: .bold))
                        .foregroundStyle(CT.textHeading)
                        .lineLimit(1)
                    Text(email)
                        .font(.system(size: 11))
                        .foregroundStyle(CT.actionPrimary)
                        .lineLimit(1)
                    if let role {
                        Text(role)
                            .font(.system(size: 10, weight: .semibold))
                            .foregroundStyle(CT.actionPrimary)
                            .padding(.horizontal, 6)
                            .padding(.vertical, 3)
                            .background(Color(hex: 0xEAF5EC), in: RoundedRectangle(cornerRadius: 5))
                            .padding(.top, 6)
                    }
                }
                Spacer(minLength: 0)
            }
            .padding(.horizontal, 15)
            .padding(.vertical, 17)
            Rectangle().fill(CT.borderDefault).frame(height: 1).padding(.horizontal, 15)
            HStack(spacing: 7) {
                Image("CaetecTractor")
                    .renderingMode(.template)
                    .resizable()
                    .scaledToFit()
                    .foregroundStyle(CT.actionPrimary)
                    .frame(width: 17, height: 17)
                Text(ranchName)
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundStyle(CT.textHeading)
                    .lineLimit(1)
                Spacer()
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 12)
        }
        .background(CT.surface)
        .clipShape(RoundedRectangle(cornerRadius: 12))
        .overlay(RoundedRectangle(cornerRadius: 12).strokeBorder(CT.borderDefault, lineWidth: 1))
    }
}

/// Métrica del perfil 
struct ProfileMetricCard: View {
    private typealias CT = ColorTokens

    var asset: String
    var value: String
    var label: String
    var highlighted: Bool

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            Image(asset)
                .resizable()
                .scaledToFit()
                .frame(height: 18)
            Text(value)
                .font(.system(size: 23, weight: .bold))
                .foregroundStyle(highlighted ? Color(hex: 0x00450D) : CT.textHeading)
                .padding(.top, 3)
            Text(label)
                .font(.system(size: 10))
                .foregroundStyle(CT.textMuted)
                .lineLimit(1)
            Spacer(minLength: 0)
        }
        .padding(13)
        .frame(maxWidth: .infinity, alignment: .leading)
        .frame(height: 106)
        .background(CT.surface, in: RoundedRectangle(cornerRadius: 10))
        .overlay(RoundedRectangle(cornerRadius: 10).strokeBorder(CT.borderDefault, lineWidth: 1))
    }
}
