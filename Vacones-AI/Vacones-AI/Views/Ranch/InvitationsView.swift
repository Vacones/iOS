//
//  InvitationsView.swift
//  Vacones-AI
//
//  Created by Ximena Perez Escalante on 01/12/26.
//

import SwiftUI

/// Invitaciones: aceptar o rechazar las que
/// recibiste e invitar a tu equipo si eres propietario o encargado.
struct InvitationsView: View {
    private typealias CT = ColorTokens

    /// Regresar; sin valor cierra la pantalla de la pila de navegación.
    var onBack: (() -> Void)? = nil
    /// Al aceptar una invitación, con el rancho al que te uniste.
    var onAccepted: (_ ranchId: String) -> Void = { _ in }

    @Environment(\.dismiss) private var dismiss

    @State private var viewModel = InvitationsViewModel()
    @State private var isInviting = false

    var body: some View {
        VStack(spacing: 0) {
            BackTitleBar(title: "Invitaciones", onBack: { (onBack ?? { dismiss() })() }) {
                Button {
                    Task { await viewModel.load() }
                } label: {
                    Image(systemName: "arrow.clockwise")
                        .font(.system(size: 18, weight: .medium))
                        .foregroundStyle(CT.actionPrimary)
                }
                .accessibilityLabel("Actualizar invitaciones")
            }
            ScrollView {
                VStack(alignment: .leading, spacing: 14) {
                    Text("Únete a tu equipo")
                        .font(.system(size: 22, weight: .bold))
                        .foregroundStyle(CT.textHeading)
                    Text("Las invitaciones de tu cuenta aparecen aquí. Puedes aceptarlas o rechazarlas sin usar códigos.")
                        .font(.system(size: 13))
                        .foregroundStyle(CT.textMuted)
                    if viewModel.isLoading {
                        ProgressView().tint(CT.actionPrimary)
                            .frame(maxWidth: .infinity, minHeight: 85)
                    }
                    if let error = viewModel.errorMessage {
                        Text(error).font(.system(size: 12)).foregroundStyle(ColorPrimitives.errorRed)
                    }
                    if !viewModel.isLoading && viewModel.inbox.isEmpty {
                        SettingsSectionCard {
                            Image(systemName: "person.2.badge.plus")
                                .foregroundStyle(CT.actionPrimary)
                            Text("No tienes invitaciones pendientes")
                                .font(.system(size: 15, weight: .bold))
                                .foregroundStyle(CT.textHeading)
                                .padding(.top, 8)
                            Text("Pide al propietario o encargado que te invite con el correo de tu cuenta y pulsa actualizar.")
                                .font(.system(size: 12))
                                .foregroundStyle(CT.textMuted)
                                .padding(.top, 5)
                        }
                    }
                    ForEach(viewModel.inbox) { invitation in
                        invitationCard(invitation)
                    }
                    if !viewModel.inviterRanches.isEmpty {
                        inviteCard
                    }
                }
                .padding(.horizontal, 17)
                .padding(.vertical, 18)
            }
            .refreshable { await viewModel.load() }
        }
        .background(CT.backgroundCool.ignoresSafeArea())
        .toolbar(.hidden, for: .navigationBar)
        .task { await viewModel.load() }
        .alert("Invitar a tu equipo", isPresented: $isInviting) {
            TextField("Correo de su cuenta", text: $viewModel.inviteEmail)
                .keyboardType(.emailAddress)
                .textInputAutocapitalization(.never)
            ForEach(viewModel.assignableRoles, id: \.self) { role in
                Button("Enviar como \(role.displayName)") {
                    viewModel.inviteRole = role
                    Task { _ = await viewModel.send() }
                }
            }
            Button("Cancelar", role: .cancel) {}
        } message: {
            Text("La persona verá la invitación al iniciar sesión. Debe tener una cuenta registrada.")
        }
    }

    private func invitationCard(_ invitation: Invitation) -> some View {
        let busy = viewModel.workingId != nil
        return VStack(alignment: .leading, spacing: 0) {
            Text(invitation.ranchName)
                .font(.system(size: 16, weight: .bold))
                .foregroundStyle(CT.textHeading)
            Text("Te invitó \(invitation.invitedByName) · Rol: \(RanchRole.label(invitation.role))")
                .font(.system(size: 12))
                .foregroundStyle(CT.textMuted)
                .padding(.top, 4)
            HStack(spacing: 9) {
                Button("Rechazar") { Task { await viewModel.decline(invitation) } }
                    .buttonStyle(.vaconesOutlined)
                Button(busy ? "Espera…" : "Aceptar") {
                    Task {
                        if let ranchId = await viewModel.accept(invitation) { onAccepted(ranchId) }
                    }
                }
                .buttonStyle(PrimaryButtonStyle(height: 44, cornerRadius: 22, font: .system(size: 14, weight: .medium)))
            }
            .disabled(busy)
            .padding(.top, 14)
        }
        .cardStyle(padding: 16, cornerRadius: 16)
    }

    private var inviteCard: some View {
        SettingsSectionCard {
            Text("Invitar a tu equipo")
                .font(.system(size: 16, weight: .bold))
                .foregroundStyle(CT.textHeading)
            Text("Selecciona el rancho y envía una invitación a una cuenta registrada.")
                .font(.system(size: 12))
                .foregroundStyle(CT.textMuted)
                .padding(.top, 5)
            Menu {
                ForEach(viewModel.inviterRanches) { ranch in
                    Button(ranch.name) { Task { await viewModel.selectRanch(ranch.id) } }
                }
            } label: {
                Text("\(viewModel.selectedRanch?.name ?? "Elegir rancho") ▾")
                    .font(.system(size: 14))
                    .foregroundStyle(CT.actionPrimary)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.vertical, 9)
            }
            .padding(.top, 9)
            Button("Nueva invitación") {
                viewModel.prepareInvite()
                isInviting = true
            }
            .buttonStyle(PrimaryButtonStyle(height: 44, cornerRadius: 22, font: .system(size: 14, weight: .medium)))
            .disabled(!viewModel.canInvite)
            if let notice = viewModel.sentNotice {
                Text(notice).font(.system(size: 12)).foregroundStyle(CT.actionPrimary).padding(.top, 6)
            }
            if let error = viewModel.sendError {
                Text(error).font(.system(size: 12)).foregroundStyle(ColorPrimitives.errorRed).padding(.top, 6)
            }
            if !viewModel.sent.isEmpty {
                Text("Pendientes de respuesta")
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundStyle(CT.textHeading)
                    .padding(.top, 9)
                ForEach(viewModel.sent) { sent in
                    Text("\(sent.fullName) · \(sent.email) · \(RanchRole.label(sent.role))")
                        .font(.system(size: 12))
                        .foregroundStyle(CT.textMuted)
                        .padding(.top, 6)
                }
            }
        }
    }
}

#Preview {
    InvitationsView()
}
