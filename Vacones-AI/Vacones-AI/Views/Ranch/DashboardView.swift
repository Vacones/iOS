//
//  DashboardView.swift
//  Vacones-AI
//
//  Created by Ximena Perez Escalante on 23/11/26.
//

import SwiftUI

/// Inicio: encabezado con el rancho activo,
/// saludo, Primeros pasos, cuatro métricas y los últimos análisis.
struct DashboardView: View {
    private typealias CT = ColorTokens

    var onLogout: () -> Void = {}

    @Environment(AppSession.self) private var session
    @Environment(MainNavigator.self) private var navigator
    @State private var viewModel: DashboardViewModel
    @State private var isCreatingCorral = false
    @State private var isShowingProfile = false

    init(ranch: Ranch, onLogout: @escaping () -> Void = {}) {
        _viewModel = State(initialValue: DashboardViewModel(ranch: ranch))
        self.onLogout = onLogout
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                header
                    .padding(.bottom, 18)
                content
            }
            .padding(16)
        }
        .refreshable { await viewModel.load() }
        .background(CT.background.ignoresSafeArea())
        .toolbar(.hidden, for: .navigationBar)
        .navigationDestination(isPresented: $isShowingProfile) {
            UserProfileView(ranch: viewModel.ranch, onLogout: onLogout)
        }
        .task { await viewModel.load() }
        .alert("Nuevo corral", isPresented: $isCreatingCorral) {
            TextField("Ej. Corral 2", text: $viewModel.corralName)
            Button("Crear") { Task { _ = await viewModel.createCorral() } }
            Button("Cancelar", role: .cancel) {}
        } message: {
            Text("Usa un nombre que tu equipo reconozca en el rancho.")
        }
    }

    // MARK: Encabezado

    private var header: some View {
        HStack(spacing: 9) {
            Image("CaetecTractor")
                .renderingMode(.template)
                .resizable()
                .scaledToFit()
                .foregroundStyle(.white)
                .frame(width: 24, height: 24)
                .frame(width: 38, height: 38)
                .background(CT.actionPrimary, in: RoundedRectangle(cornerRadius: 10))
            Menu {
                ForEach(session.ranches) { ranch in
                    Button(ranch.name) { session.select(ranch.id) }
                }
            } label: {
                VStack(alignment: .leading, spacing: 0) {
                    Text("VACONES AI")
                        .font(.system(size: 15, weight: .black))
                        .foregroundStyle(CT.textHeading)
                    HStack(spacing: 0) {
                        Text(viewModel.ranch.name)
                            .font(.system(size: 11))
                            .foregroundStyle(CT.textMuted)
                            .lineLimit(1)
                        if session.ranches.count > 1 {
                            Image(systemName: "arrowtriangle.down.fill")
                                .font(.system(size: 7))
                                .foregroundStyle(CT.textMuted)
                                .padding(.leading, 4)
                                .accessibilityLabel("Cambiar rancho")
                        }
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
            }
            .disabled(session.ranches.count < 2)
            Button {
                isShowingProfile = true
            } label: {
                Image(systemName: "person.crop.circle")
                    .font(.system(size: 28))
                    .foregroundStyle(CT.actionPrimary)
                    .frame(width: 38, height: 38)
                    .background(Color(hex: 0xE8EEE9), in: Circle())
            }
            .buttonStyle(.plain)
            .accessibilityLabel("Perfil")
        }
    }

    // MARK: Contenido

    @ViewBuilder private var content: some View {
        if viewModel.isLoading {
            VStack(spacing: 12) {
                ProgressView().tint(CT.actionPrimary).controlSize(.large)
                Text("Cargando el resumen del rancho…")
                    .font(.system(size: 14))
                    .foregroundStyle(CT.textMuted)
            }
            .frame(maxWidth: .infinity, minHeight: 250)
        } else if let error = viewModel.errorMessage, viewModel.dashboard == nil {
            Text(error)
                .font(.system(size: 14))
                .foregroundStyle(CT.textHeading)
                .padding(.vertical, 16)
            Button("Reintentar") { Task { await viewModel.load() } }
                .buttonStyle(PrimaryButtonStyle(fullWidth: false, height: 40, cornerRadius: 20,
                                                font: .system(size: 14, weight: .medium)))
        } else if let dashboard = viewModel.dashboard {
            WelcomeCard(firstName: viewModel.firstName, analysisCount: dashboard.completedAnalyses)
            if viewModel.needsFirstSteps {
                FirstStepsCard(dashboard: dashboard, canEdit: viewModel.canEdit,
                               onCreateCorral: { isCreatingCorral = true },
                               onRegisterCow: { navigator.registerCow() },
                               onAnalyze: { navigator.selection = .analyze })
                    .padding(.top, 12)
            }
            if let error = viewModel.corralError {
                Text(error).font(.system(size: 12)).foregroundStyle(ColorPrimitives.errorRed).padding(.top, 8)
            }
            metrics(dashboard)
                .padding(.top, 12)
            recentHeader
                .padding(.top, 18)
            recentList
        }
    }

    private func metrics(_ dashboard: RanchDashboard) -> some View {
        VStack(spacing: 10) {
            HStack(spacing: 10) {
                MetricCard(label: "Total ganado", value: "\(dashboard.activeCows)",
                           caption: "vacas activas · \(dashboard.corrals) corrales", systemImage: "pawprint")
                MetricCard(label: "Análisis", value: "\(dashboard.completedAnalyses)",
                           caption: "completados", systemImage: "clock.arrow.circlepath")
            }
            HStack(spacing: 10) {
                MetricCard(label: "Promedio BCS", value: dashboard.averageSavedBcs.map(DisplayFormat.bcs) ?? "—",
                           caption: "evaluaciones guardadas", systemImage: "heart")
                MetricCard(label: "Atención", value: "\(dashboard.lowBcsAssessments)",
                           caption: "evaluaciones bajas", systemImage: "exclamationmark.triangle",
                           attention: dashboard.lowBcsAssessments > 0)
            }
        }
    }

    private var recentHeader: some View {
        HStack(spacing: 8) {
            Text("Últimos análisis")
                .font(.system(size: 17, weight: .bold))
                .foregroundStyle(CT.textHeading)
            Text("Recientes")
                .font(.system(size: 10, weight: .bold))
                .foregroundStyle(CT.actionPrimary)
                .padding(.horizontal, 8)
                .padding(.vertical, 4)
                .background(Color(hex: 0xEAF2FF), in: Capsule())
            Spacer()
            Button {
                Task { await viewModel.loadRecent() }
            } label: {
                Image(systemName: "arrow.clockwise")
                    .font(.system(size: 18, weight: .medium))
                    .foregroundStyle(CT.actionPrimary)
                    .frame(width: 44, height: 44)
            }
            .accessibilityLabel("Actualizar análisis recientes")
        }
    }

    @ViewBuilder private var recentList: some View {
        if viewModel.isLoadingRecent {
            message("Cargando análisis recientes…")
        } else if let error = viewModel.recentError {
            message(error)
            Button("Reintentar") { Task { await viewModel.loadRecent() } }
                .font(.system(size: 14, weight: .medium))
                .foregroundStyle(CT.actionPrimary)
        } else if viewModel.recent.isEmpty {
            message("Todavía no hay análisis completados en este rancho.")
        } else {
            VStack(spacing: 10) {
                ForEach(viewModel.recent) { item in
                    RecentActivityCard(cow: item.cow, bcs: item.assessment.bcs, date: item.assessment.date,
                                       ranchId: viewModel.ranch.id)
                }
            }
            HStack {
                Spacer()
                Button("Ver todo el historial →") { navigator.selection = .history }
                    .font(.system(size: 11, weight: .medium))
                    .foregroundStyle(CT.actionPrimary)
                    .padding(.vertical, 10)
            }
        }
    }

    private func message(_ text: String) -> some View {
        Text(text)
            .font(.system(size: 12))
            .foregroundStyle(CT.textMuted)
            .padding(.vertical, 18)
    }
}
