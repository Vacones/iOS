//
//  RanchMembersView.swift
//  Vacones-AI
//
//  Created by Ximena Perez Escalante on 23/11/26.
//

import SwiftUI

/// Miembros del rancho y su rol. Solo el dueño puede agregar personas.
struct RanchMembersView: View {
    private typealias CT = ColorTokens

    @State private var viewModel: RanchMembersViewModel
    @State private var isAdding = false

    init(ranch: Ranch) {
        _viewModel = State(initialValue: RanchMembersViewModel(ranch: ranch))
    }

    var body: some View {
        DetailTemplate(title: "Miembros", subtitle: viewModel.ranch.name,
                       isLoading: viewModel.isLoading,
                       errorMessage: isAdding ? nil : viewModel.errorMessage,
                       onRefresh: { await viewModel.load() }) {
            Text("\(viewModel.members.count) personas con acceso")
                .font(Typography.bodySmall)
                .foregroundStyle(CT.textSecondary)

            ForEach(viewModel.members) { member in
                MemberRow(name: member.fullName, email: member.email,
                          role: member.role.displayName, isActive: member.status == "active")
            }

            if !viewModel.canManage {
                Label("Solo el dueño del rancho puede agregar miembros.", systemImage: "info.circle")
                    .font(Typography.captionRegular)
                    .foregroundStyle(CT.textMuted)
            }
        } dock: {
            if viewModel.canManage {
                Button {
                    isAdding = true
                } label: {
                    Label("Agregar miembro", systemImage: "person.badge.plus")
                }
                .buttonStyle(.vaconesPrimary)
            }
        }
        .task { await viewModel.load() }
        .sheet(isPresented: $isAdding) {
            FormSheetTemplate(title: "Agregar miembro", saveTitle: "Agregar",
                              canSave: viewModel.canAdd, isSaving: viewModel.isSaving,
                              errorMessage: viewModel.errorMessage,
                              onSave: { await viewModel.addMember() }) {
                FormTextField(label: "Correo de la cuenta", prompt: "nombre@rancho.mx",
                              text: $viewModel.newMemberEmail, keyboard: .emailAddress)
                    .textInputAutocapitalization(.never)
                VStack(alignment: .leading, spacing: 6) {
                    Text("Rol")
                        .font(Typography.label)
                        .foregroundStyle(CT.textSecondary)
                    Picker("Rol", selection: $viewModel.newMemberRole) {
                        ForEach(viewModel.assignableRoles, id: \.self) { role in
                            Text(role.displayName).tag(role)
                        }
                    }
                    .pickerStyle(.segmented)
                }
                Text("La persona debe tener una cuenta en Vacones AI.")
                    .font(Typography.captionRegular)
                    .foregroundStyle(CT.textMuted)
            }
        }
    }
}
