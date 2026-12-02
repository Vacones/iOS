//
//  CowsView.swift
//  Vacones-AI
//
//  Created by Ximena Perez Escalante on 23/11/26.
//

import SwiftUI

/// Mi Ganado
/// búsqueda, filtros, orden, tarjetas con el último BCS y "Registrar Vaca".
struct CowsView: View {
    private typealias CT = ColorTokens

    @Environment(MainNavigator.self) private var navigator
    @State private var viewModel: CowsViewModel
    @State private var isCreating = false

    private let hairline = ColorPrimitives.hairline

    init(ranch: Ranch) {
        _viewModel = State(initialValue: CowsViewModel(ranch: ranch))
    }

    var body: some View {
        VStack(spacing: 0) {
            CaetecTopBar(height: 55, onBrandTap: navigator.goHome) {
                if !viewModel.isLoading && viewModel.errorMessage == nil {
                    syncBadge
                }
            }
            ScrollView {
                LazyVStack(alignment: .leading, spacing: 0) {
                    titleRow
                        .padding(.horizontal, 17)
                        .padding(.top, 17)
                    SearchField(prompt: "Buscar por arete, nombre o corral…", text: $viewModel.searchText)
                        .padding(.horizontal, 17)
                        .padding(.top, 16)
                    chips
                        .padding(.top, 17)
                    countAndSort
                        .padding(.horizontal, 17)
                        .padding(.top, 19)
                        .padding(.bottom, 9)
                    list
                    Spacer(minLength: 16)
                }
            }
            .refreshable { await viewModel.refresh() }
        }
        .background(CT.backgroundCool.ignoresSafeArea())
        .toolbar(.hidden, for: .navigationBar)
        .navigationDestination(for: Cow.self) { cow in
            CowDetailView(ranch: viewModel.ranch, cow: cow, onChange: { await viewModel.refresh() })
        }
        .task { await viewModel.load() }
        .onAppear(perform: openPendingForm)
        .onChange(of: navigator.pendingNewCow) { _, _ in openPendingForm() }
        .sheet(isPresented: $isCreating) {
            CowFormSheet(corrals: viewModel.corrals, isSaving: viewModel.isSaving,
                         errorMessage: viewModel.formError,
                         onSave: { form in await viewModel.createCow(form) != nil },
                         onCreateCorral: { name in await viewModel.createCorral(named: name) })
        }
    }

    private func openPendingForm() {
        guard navigator.pendingNewCow else { return }
        navigator.pendingNewCow = false
        viewModel.clearFormError()
        isCreating = true
    }

    private var syncBadge: some View {
        Button {
            Task { await viewModel.refresh() }
        } label: {
            HStack(spacing: 4) {
                Image(systemName: "checkmark.icloud")
                    .font(.system(size: 11))
                Text(viewModel.isLoadingAssessments ? "Actualizando"
                     : (viewModel.failedAssessmentIds.isEmpty ? "Sincronizado" : "Reintentar"))
                    .font(.system(size: 10, weight: .bold))
            }
            .foregroundStyle(CT.actionPrimary)
            .padding(.horizontal, 9)
            .padding(.vertical, 5)
            .background(Color(hex: 0xF1F7FF), in: Capsule())
            .overlay(Capsule().strokeBorder(Color(hex: 0xE0E7EF), lineWidth: 1))
        }
        .buttonStyle(.plain)
    }

    private var titleRow: some View {
        HStack {
            VStack(alignment: .leading, spacing: 0) {
                Text("Mi Ganado")
                    .font(.system(size: 22, weight: .bold))
                    .foregroundStyle(CT.textHeading)
                Text("\(viewModel.cows.count) animales registrados activos")
                    .font(.system(size: 11))
                    .foregroundStyle(Color(hex: 0x505950))
            }
            Spacer()
            Button {
                viewModel.clearFormError()
                isCreating = true
            } label: {
                HStack(spacing: 3) {
                    Image(systemName: "plus").font(.system(size: 14, weight: .semibold))
                    Text("Registrar Vaca")
                }
            }
            .buttonStyle(.vaconesPrimaryCompact)
            .disabled(viewModel.ranch.role == .viewer)
        }
    }

    private var chips: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 7) {
                CowFilterChip(label: "Todos", count: viewModel.cows.count,
                              isSelected: viewModel.filter == .all && viewModel.selectedCorralId == nil) {
                    viewModel.setFilter(.all)
                }
                CowFilterChip(label: "Atención requerida", count: viewModel.attentionCount,
                              isSelected: viewModel.filter == .attention, isWarning: true) {
                    viewModel.setFilter(.attention)
                }
                .disabled(viewModel.isLoadingAssessments || !viewModel.failedAssessmentIds.isEmpty)
                ForEach(viewModel.corrals) { corral in
                    CowFilterChip(label: corral.name, isSelected: viewModel.selectedCorralId == corral.id) {
                        viewModel.selectCorral(corral.id)
                    }
                }
                CowFilterChip(label: "Archivadas", count: viewModel.archivedCows.count,
                              isSelected: viewModel.filter == .archived) {
                    viewModel.setFilter(.archived)
                }
            }
            .padding(.horizontal, 17)
        }
    }

    private var countAndSort: some View {
        HStack {
            Text("Mostrando \(viewModel.shownCows.count) de \(viewModel.totalForFilter)")
                .font(.system(size: 10, weight: .semibold))
                .foregroundStyle(Color(hex: 0x4D584F))
            Spacer()
            Menu {
                ForEach(CowsViewModel.Sort.allCases, id: \.self) { sort in
                    Button(sort.label) { viewModel.sort = sort }
                }
            } label: {
                HStack(spacing: 3) {
                    Image(systemName: "slider.horizontal.3").font(.system(size: 11))
                    Text("Ordenar por: \(viewModel.sort.label) ⌄")
                        .font(.system(size: 10, weight: .semibold))
                }
                .foregroundStyle(CT.textHeading)
                .padding(.horizontal, 8)
                .padding(.vertical, 6)
                .background(CT.surface, in: RoundedRectangle(cornerRadius: 8))
                .overlay(RoundedRectangle(cornerRadius: 8).strokeBorder(hairline, lineWidth: 1))
            }
        }
    }

    @ViewBuilder private var list: some View {
        if viewModel.isLoading {
            message("Cargando tu ganado…")
        } else if let error = viewModel.errorMessage {
            VStack(spacing: 8) {
                message(error)
                Button("Reintentar") { Task { await viewModel.refresh() } }
                    .buttonStyle(PrimaryButtonStyle(fullWidth: false, height: 40, cornerRadius: 20,
                                                    font: .system(size: 14, weight: .medium)))
            }
            .frame(maxWidth: .infinity)
        } else if viewModel.visibleCows.isEmpty {
            message(emptyMessage)
        } else {
            ForEach(viewModel.shownCows) { cow in
                NavigationLink(value: cow) {
                    CowListCard(cow: cow, ranchId: viewModel.ranch.id, latest: viewModel.latest(for: cow),
                                delta: viewModel.delta(for: cow),
                                isPending: viewModel.isLoadingAssessments && viewModel.latest(for: cow) == nil,
                                didFail: viewModel.failedAssessmentIds.contains(cow.id))
                }
                .buttonStyle(.plain)
                .padding(.horizontal, 17)
                .padding(.vertical, 7)
            }
            if viewModel.visibleCows.count > viewModel.visibleCount {
                Button("Mostrar más vacas") { viewModel.showMore() }
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundStyle(CT.actionPrimary)
                    .frame(maxWidth: .infinity)
                    .frame(height: 40)
                    .background(CT.surface, in: Capsule())
                    .padding(.horizontal, 17)
                    .padding(.vertical, 8)
            }
            if !viewModel.failedAssessmentIds.isEmpty {
                Text("No se cargaron todas las evaluaciones. Toca Reintentar para volver a consultar.")
                    .font(.system(size: 11))
                    .foregroundStyle(Color(hex: 0xAB5B1D))
                    .padding(18)
            }
        }
    }

    private var emptyMessage: String {
        if viewModel.filter == .attention { return "No hay vacas con BCS fuera del rango de referencia." }
        if !Validation.trimmed(viewModel.searchText).isEmpty { return "No encontramos vacas con esa búsqueda." }
        if viewModel.filter == .archived { return "No hay vacas archivadas." }
        return "Aún no hay vacas. Registra la primera para comenzar."
    }

    private func message(_ text: String) -> some View {
        Text(text)
            .font(.system(size: 12))
            .foregroundStyle(CT.textMuted)
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.horizontal, 22)
            .padding(.vertical, 26)
    }
}

/// Chip de filtro de Mi Ganado con contador.
struct CowFilterChip: View {
    private typealias CT = ColorTokens

    var label: String
    var count: Int? = nil
    var isSelected: Bool
    var isWarning = false
    var action: () -> Void

    @Environment(\.isEnabled) private var isEnabled

    var body: some View {
        let warningRed = Color(hex: 0xB32626)
        let foreground: Color = isSelected ? .white : (isWarning ? warningRed : CT.textHeading)
        Button(action: action) {
            HStack(spacing: 0) {
                if isWarning {
                    Text("● ").font(.system(size: 9)).foregroundStyle(isSelected ? .white : Color(hex: 0xC12929))
                }
                Text(label)
                    .font(.system(size: 10, weight: isSelected ? .bold : .semibold))
                    .foregroundStyle(isEnabled ? foreground : CT.textMuted)
                    .lineLimit(1)
                if let count {
                    Text("\(count)")
                        .font(.system(size: 9, weight: .bold))
                        .foregroundStyle(foreground)
                        .padding(.horizontal, 5)
                        .padding(.vertical, 1)
                        .background(isSelected ? Color.white.opacity(0.2)
                                    : (isWarning ? Color(hex: 0xFFEEEE) : Color(hex: 0xEAF0EA)),
                                    in: RoundedRectangle(cornerRadius: 10))
                        .padding(.leading, 4)
                }
            }
            .padding(.horizontal, 11)
            .padding(.vertical, 7)
            .background(isSelected ? CT.actionPrimary : CT.surface, in: Capsule())
            .overlay(Capsule().strokeBorder(isSelected ? CT.actionPrimary
                                            : (isWarning ? Color(hex: 0xF1B4B4) : ColorPrimitives.hairline),
                                            lineWidth: 1))
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }
}
