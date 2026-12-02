//
//  CowDetailView.swift
//  Vacones-AI
//
//  Created by Ximena Perez Escalante on 23/11/26.
//

import SwiftUI

/// Ficha de la vaca:
/// foto y datos, condición corporal actual, evolución, notas, "Editar datos"
/// y "Realizar Nuevo Escaneo a esta Vaca".
struct CowDetailView: View {
    private typealias CT = ColorTokens

    @Environment(\.dismiss) private var dismiss
    @Environment(MainNavigator.self) private var navigator
    @State private var viewModel: CowDetailViewModel
    @State private var isEditing = false
    @State private var confirmArchive = false
    @State private var isShowingLactations = false
    var onChange: () async -> Void

    init(ranch: Ranch, cow: Cow, onChange: @escaping () async -> Void = {}) {
        _viewModel = State(initialValue: CowDetailViewModel(ranch: ranch, cow: cow))
        self.onChange = onChange
    }

    var body: some View {
        let cow = viewModel.cow
        VStack(spacing: 0) {
            BackTitleBar(title: cow.map { "#\($0.earTag) \($0.displayName)" } ?? "Vaca",
                         subtitle: "BovinScan Diagnostic AI", subtitleDot: true, height: 55,
                         onBack: { dismiss() }) {
                optionsMenu
            }
            ScrollView {
                VStack(alignment: .leading, spacing: 15) {
                    if let error = viewModel.errorMessage, !isEditing {
                        Text(error).font(.system(size: 12)).foregroundStyle(ColorPrimitives.errorRed)
                    }
                    if let cow {
                        CowProfileHeroCard(cow: cow, ranchId: viewModel.ranch.id, ageText: viewModel.ageText,
                                           daysInMilk: viewModel.daysInMilkValue, corralName: viewModel.corralName)
                    }
                    CurrentBCSCard(records: viewModel.newestFirst)
                    BCSTrendCard(records: viewModel.newestFirst)
                    if let notes = cow?.notes, !notes.isEmpty {
                        VStack(alignment: .leading, spacing: 2) {
                            Text("Notas").font(.system(size: 13, weight: .bold)).foregroundStyle(CT.textHeading)
                            Text(notes).font(.system(size: 12)).foregroundStyle(CT.textMuted)
                        }
                        .cardStyle(padding: 15, cornerRadius: 12, border: Color(hex: 0xCCD8C9))
                    }
                    if viewModel.isLoading {
                        Text("Actualizando evaluaciones…")
                            .font(.system(size: 11))
                            .foregroundStyle(CT.textMuted)
                    }
                }
                .padding(.horizontal, 16)
                .padding(.top, 15)
                .padding(.bottom, 18)
            }
            .refreshable { await viewModel.load() }

            VStack(spacing: 9) {
                Button {
                    isEditing = true
                } label: {
                    Label("Editar datos de esta vaca", systemImage: "pencil")
                        .font(.system(size: 14, weight: .semibold))
                }
                .buttonStyle(.vaconesOutlined)
                .disabled(cow == nil)
                Button {
                    if let cow { navigator.scan(cow) }
                } label: {
                    Text("◎ Realizar Nuevo Escaneo a esta Vaca")
                }
                .buttonStyle(PrimaryButtonStyle(height: 48, cornerRadius: 10, font: .system(size: 13, weight: .bold)))
                .disabled(cow?.status != .active)
            }
            .padding(.horizontal, 17)
            .padding(.top, 4)
            .padding(.bottom, 9)
        }
        .background(CT.backgroundCool.ignoresSafeArea())
        .toolbar(.hidden, for: .navigationBar)
        .task { await viewModel.load() }
        .navigationDestination(isPresented: $isShowingLactations) {
            if let cow { LactationsView(ranch: viewModel.ranch, cow: cow) }
        }
        .confirmationDialog("¿Archivar esta vaca?", isPresented: $confirmArchive, titleVisibility: .visible) {
            Button("Archivar", role: .destructive) {
                Task {
                    await viewModel.archive()
                    await onChange()
                }
            }
        } message: {
            Text("Dejará de aparecer en Mi Ganado. Su historial se conserva.")
        }
        .sheet(isPresented: $isEditing) {
            if let cow {
                CowFormSheet(corrals: viewModel.corrals, initialCow: cow, isSaving: viewModel.isSaving,
                             errorMessage: viewModel.errorMessage,
                             onSave: { form in
                                 let saved = await viewModel.save(form)
                                 if saved { await onChange() }
                                 return saved
                             },
                             onCreateCorral: { name in await viewModel.createCorral(named: name) })
            }
        }
    }

    private var optionsMenu: some View {
        Menu {
            Button("Editar vaca", systemImage: "pencil") { isEditing = true }
            Button("Lactancias", systemImage: "drop") { isShowingLactations = true }
            if viewModel.cow?.status == .active {
                Button("Archivar vaca", systemImage: "archivebox", role: .destructive) { confirmArchive = true }
            }
        } label: {
            Image(systemName: "ellipsis")
                .rotationEffect(.degrees(90))
                .font(.system(size: 18, weight: .semibold))
                .foregroundStyle(CT.textHeading)
                .frame(width: 30, height: 30)
        }
        .accessibilityLabel("Opciones")
    }
}
