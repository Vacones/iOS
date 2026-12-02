//
//  CorralsView.swift
//  Vacones-AI
//
//  Created by Ximena Perez Escalante on 23/11/26.
//

import SwiftUI

/// Corrales del rancho con cuántas vacas activas tiene cada uno.
struct CorralsView: View {
    private typealias CT = ColorTokens

    @State private var viewModel: CorralsViewModel
    @State private var isEditing = false

    init(ranch: Ranch) {
        _viewModel = State(initialValue: CorralsViewModel(ranch: ranch))
    }

    var body: some View {
        DetailTemplate(title: "Corrales", subtitle: viewModel.ranch.name,
                       isLoading: viewModel.isLoading,
                       errorMessage: isEditing ? nil : viewModel.errorMessage,
                       onRefresh: { await viewModel.load() }) {
            if viewModel.corrals.isEmpty && !viewModel.isLoading {
                EmptyStateView(systemImage: "square.grid.2x2", title: "Sin corrales",
                               message: "Agrupa tus vacas por corral o lote para filtrarlas en Mi Ganado.",
                               actionTitle: "Crear corral") {
                    viewModel.startCreating()
                    isEditing = true
                }
            }
            ForEach(viewModel.corrals) { corral in
                Menu {
                    Button("Renombrar", systemImage: "pencil") {
                        viewModel.startRenaming(corral)
                        isEditing = true
                    }
                } label: {
                    CorralRow(name: corral.name, cowCount: viewModel.cowCounts[corral.id] ?? 0)
                }
                .buttonStyle(.plain)
            }
        } dock: {
            Button {
                viewModel.startCreating()
                isEditing = true
            } label: {
                Label("Nuevo corral", systemImage: "plus")
            }
            .buttonStyle(.vaconesPrimary)
        }
        .task { await viewModel.load() }
        .sheet(isPresented: $isEditing) {
            FormSheetTemplate(title: viewModel.editing == nil ? "Nuevo corral" : "Renombrar corral",
                              canSave: viewModel.canSave, isSaving: viewModel.isSaving,
                              errorMessage: viewModel.errorMessage,
                              onSave: { await viewModel.save() }) {
                FormTextField(label: "Nombre", prompt: "Corral 1 - Alta producción", text: $viewModel.draftName)
            }
        }
    }
}
