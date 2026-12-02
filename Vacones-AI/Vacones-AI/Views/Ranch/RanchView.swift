//
//  RanchView.swift
//  Vacones-AI
//
//  Created by Ximena Perez Escalante on 01/12/26.
//

import SwiftUI

/// Datos de "Mi rancho": corrales y equipo del rancho activo.
@Observable
final class RanchViewModel {
    let ranch: Ranch
    private(set) var corrals: [Corral] = []
    private(set) var members: [RanchMember] = []
    private(set) var isLoading = false
    private(set) var isSaving = false
    private(set) var errorMessage: String?
    private(set) var corralError: String?
    var corralName = ""

    private let ranchRequirement: RanchRequirementProtocol
    private let corralRequirement: CorralRequirementProtocol

    init(ranch: Ranch,
         ranchRequirement: RanchRequirementProtocol = RanchRequirement.shared,
         corralRequirement: CorralRequirementProtocol = CorralRequirement.shared) {
        self.ranch = ranch
        self.ranchRequirement = ranchRequirement
        self.corralRequirement = corralRequirement
    }

    var canEdit: Bool { ranch.role != .viewer }
    var canInvite: Bool { ranch.role == .owner || ranch.role == .manager }

    func load() async {
        isLoading = corrals.isEmpty && members.isEmpty
        errorMessage = nil
        defer { isLoading = false }
        do {
            async let corralList = corralRequirement.getCorrals(ranchId: ranch.id)
            async let memberList = ranchRequirement.getMembers(ranchId: ranch.id)
            corrals = try await corralList
            members = try await memberList
        } catch {
            errorMessage = error.userMessage
        }
    }

    func createCorral() async {
        isSaving = true
        corralError = nil
        defer { isSaving = false }
        do {
            let corral = try await corralRequirement.createCorral(ranchId: ranch.id, name: corralName)
            corrals.append(corral)
            corralName = ""
        } catch APIError.conflict {
            corralError = "Ya existe un corral con ese nombre."
        } catch {
            corralError = error.userMessage
        }
    }
}

/// "Mi rancho": rancho activo (y cambiarlo),
/// corrales, invitar al equipo y la lista de miembros.
struct RanchView: View {
    private typealias CT = ColorTokens

    @Environment(\.dismiss) private var dismiss
    @Environment(AppSession.self) private var session
    @Environment(MainNavigator.self) private var navigator
    @State private var viewModel: RanchViewModel?
    @State private var isCreatingCorral = false
    @State private var isAddingRanch = false
    @State private var isShowingInvitations = false
    @State private var userEmail = ""

    var body: some View {
        VStack(spacing: 0) {
            BackTitleBar(title: "Mi rancho", subtitle: "Corrales, equipo e invitaciones", onBack: { dismiss() })
            if let viewModel, viewModel.isLoading {
                ProgressView().tint(CT.actionPrimary).controlSize(.large)
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
            } else {
                ScrollView {
                    VStack(alignment: .leading, spacing: 15) {
                        if let error = viewModel?.errorMessage {
                            Text(error).font(.system(size: 13)).foregroundStyle(CT.textHeading)
                            Button("Reintentar") { Task { await viewModel?.load() } }
                                .font(.system(size: 14, weight: .medium))
                                .foregroundStyle(CT.actionPrimary)
                        }
                        activeRanchCard
                        if let viewModel {
                            corralsCard(viewModel)
                            if viewModel.canInvite { inviteCard }
                            teamCard(viewModel)
                        }
                    }
                    .padding(.horizontal, 17)
                    .padding(.vertical, 18)
                }
                .refreshable { await viewModel?.load() }
            }
        }
        .background(CT.backgroundCool.ignoresSafeArea())
        .toolbar(.hidden, for: .navigationBar)
        .task(id: session.selectedRanch?.id) {
            guard let ranch = session.selectedRanch else { return }
            let model = RanchViewModel(ranch: ranch)
            viewModel = model
            await model.load()
            if userEmail.isEmpty, let email = try? await UserProfileRequirement.shared.getProfile().email {
                userEmail = email
            }
        }
        .navigationDestination(isPresented: $isShowingInvitations) {
            InvitationsView(onAccepted: { ranchId in
                navigator.goHome()
                Task { await session.didJoin(ranchId: ranchId) }
            })
            .hidesBottomBar()
        }
        .fullScreenCover(isPresented: $isAddingRanch) {
            SetupView(userEmail: userEmail, canCancel: true,
                      onFinish: { ranch, cow in
                          isAddingRanch = false
                          navigator.goHome()
                          if let cow { navigator.scan(cow) }
                          Task { await session.didJoin(ranchId: ranch?.id) }
                      },
                      onCancel: { isAddingRanch = false },
                      onJoined: { ranchId in
                          isAddingRanch = false
                          navigator.goHome()
                          Task { await session.didJoin(ranchId: ranchId) }
                      })
        }
        .alert("Nuevo corral", isPresented: $isCreatingCorral) {
            TextField("Ej. Corral 2", text: Binding(get: { viewModel?.corralName ?? "" },
                                                    set: { viewModel?.corralName = $0 }))
            Button("Crear") { Task { await viewModel?.createCorral() } }
            Button("Cancelar", role: .cancel) {}
        } message: {
            Text("Usa un nombre que tu equipo reconozca en el rancho.")
        }
    }

    private var activeRanchCard: some View {
        SettingsSectionCard {
            Text("RANCHO ACTIVO")
                .font(.system(size: 9, weight: .bold))
                .foregroundStyle(CT.textMuted)
            Menu {
                ForEach(session.ranches) { ranch in
                    Button(ranch.name) { session.select(ranch.id) }
                }
            } label: {
                HStack(spacing: 0) {
                    Text(session.selectedRanch?.name ?? "Sin rancho")
                        .font(.system(size: 17, weight: .bold))
                        .foregroundStyle(CT.textHeading)
                    if session.ranches.count > 1 {
                        Text("  Cambiar ▾").font(.system(size: 11)).foregroundStyle(CT.actionPrimary)
                    }
                }
                .padding(.vertical, 4)
            }
            .disabled(session.ranches.count < 2)
            if let role = session.selectedRanch?.role {
                Text("Tu rol: \(role.displayName)")
                    .font(.system(size: 12))
                    .foregroundStyle(CT.textMuted)
            }
            Button {
                isAddingRanch = true
            } label: {
                Label("Crear o unirme a otro rancho", systemImage: "plus")
            }
            .buttonStyle(.vaconesOutlined)
            .padding(.top, 10)
        }
    }

    private func corralsCard(_ viewModel: RanchViewModel) -> some View {
        SettingsSectionCard {
            SettingsSectionTitle(systemImage: "square.grid.2x2", title: "Corrales", count: "\(viewModel.corrals.count)")
                .padding(.bottom, 8)
            if viewModel.corrals.isEmpty {
                Text("Todavía no hay corrales. Crea uno para ubicar a tus vacas.")
                    .font(.system(size: 12))
                    .foregroundStyle(CT.textMuted)
            } else {
                ForEach(viewModel.corrals) { corral in
                    Text(corral.name)
                        .font(.system(size: 13))
                        .foregroundStyle(CT.textHeading)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(.vertical, 7)
                    Rectangle().fill(CT.borderDefault).frame(height: 1)
                }
            }
            if let error = viewModel.corralError {
                Text(error).font(.system(size: 12)).foregroundStyle(ColorPrimitives.errorRed).padding(.top, 6)
            }
            if viewModel.canEdit {
                Button {
                    isCreatingCorral = true
                } label: {
                    Label("Nuevo corral", systemImage: "plus")
                        .font(.system(size: 14, weight: .medium))
                        .foregroundStyle(CT.actionPrimary)
                }
                .padding(.top, 10)
            }
        }
    }

    private var inviteCard: some View {
        SettingsSectionCard {
            SettingsSectionTitle(systemImage: "person.badge.plus", title: "Invitar a tu equipo")
            Text("Invita a una cuenta registrada. La persona podrá aceptar o rechazar desde su aplicación.")
                .font(.system(size: 12))
                .foregroundStyle(CT.textMuted)
                .padding(.top, 7)
            Button("Gestionar invitaciones") { isShowingInvitations = true }
                .buttonStyle(.vaconesOutlined)
                .padding(.top, 9)
        }
    }

    private func teamCard(_ viewModel: RanchViewModel) -> some View {
        SettingsSectionCard {
            SettingsSectionTitle(systemImage: "person.2", title: "Equipo", count: "\(viewModel.members.count)")
                .padding(.bottom, 8)
            ForEach(viewModel.members) { member in
                HStack {
                    VStack(alignment: .leading, spacing: 0) {
                        Text(member.fullName)
                            .font(.system(size: 13, weight: .semibold))
                            .foregroundStyle(CT.textHeading)
                        Text(member.email)
                            .font(.system(size: 11))
                            .foregroundStyle(CT.textMuted)
                    }
                    Spacer()
                    Text(member.status == "active" ? member.role.displayName : "Desactivado")
                        .font(.system(size: 11, weight: .bold))
                        .foregroundStyle(CT.actionPrimary)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 3)
                        .background(CT.surfaceBrand, in: Capsule())
                }
                .padding(.vertical, 7)
                Rectangle().fill(CT.borderDefault).frame(height: 1)
            }
        }
    }
}
