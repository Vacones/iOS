//
//  LactationsView.swift
//  Vacones-AI
//
//  Created by Ximena Perez Escalante on 23/11/26.
//

import SwiftUI

/// Lactancias de una vaca: registrar parto y cerrar la lactancia abierta.
struct LactationsView: View {
    private typealias CT = ColorTokens

    private enum SheetKind: Identifiable {
        case start, end
        var id: Self { self }
    }

    @State private var viewModel: LactationsViewModel
    @State private var sheet: SheetKind?

    init(ranch: Ranch, cow: Cow) {
        _viewModel = State(initialValue: LactationsViewModel(ranch: ranch, cow: cow))
    }

    var body: some View {
        DetailTemplate(title: "Lactancias", subtitle: "#\(viewModel.cow.earTag) \(viewModel.cow.name ?? "")",
                       isLoading: viewModel.isLoading,
                       errorMessage: sheet == nil ? viewModel.errorMessage : nil,
                       onRefresh: { await viewModel.load() }) {
            if viewModel.lactations.isEmpty && !viewModel.isLoading {
                EmptyStateView(systemImage: "drop", title: "Sin lactancias",
                               message: "Registra el parto para empezar a contar los días en leche.")
            }
            ForEach(viewModel.sorted) { lactation in
                LactationRow(number: viewModel.number(of: lactation),
                             calvingText: DisplayFormat.shortDate(DisplayFormat.date(lactation.calvingDate)) ?? lactation.calvingDate,
                             endText: lactation.endedOn.map { DisplayFormat.shortDate(DisplayFormat.date($0)) ?? $0 },
                             daysText: viewModel.daysInMilk(lactation).map { "\($0) días" } ?? "—",
                             onEnd: lactation.isOpen ? { sheet = .end } : nil)
            }
        } dock: {
            if viewModel.openLactation == nil {
                Button {
                    sheet = .start
                } label: {
                    Label("Registrar parto", systemImage: "plus")
                }
                .buttonStyle(.vaconesPrimary)
            }
        }
        .task { await viewModel.load() }
        .sheet(item: $sheet) { kind in
            switch kind {
            case .start:
                FormSheetTemplate(title: "Registrar parto", saveTitle: "Iniciar lactancia",
                                  isSaving: viewModel.isSaving, errorMessage: viewModel.errorMessage,
                                  onSave: { await viewModel.startLactation() }) {
                    DatePicker("Fecha de parto", selection: $viewModel.calvingDate,
                               in: ...Date(), displayedComponents: .date)
                        .tint(CT.actionPrimary)
                }
            case .end:
                FormSheetTemplate(title: "Cerrar lactancia", saveTitle: "Cerrar lactancia",
                                  isSaving: viewModel.isSaving, errorMessage: viewModel.errorMessage,
                                  onSave: { await viewModel.endOpenLactation() }) {
                    DatePicker("Fecha de secado", selection: $viewModel.endDate,
                               in: ...Date(), displayedComponents: .date)
                        .tint(CT.actionPrimary)
                    Text("No puede ser anterior a la fecha de parto.")
                        .font(Typography.captionRegular)
                        .foregroundStyle(CT.textMuted)
                }
            }
        }
    }
}
