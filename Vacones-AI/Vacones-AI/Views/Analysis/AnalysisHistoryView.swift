//
//  AnalysisHistoryView.swift
//  Vacones-AI
//
//  Created by Ximena Perez Escalante on 23/11/26.
//

import SwiftUI

/// Historial de Análisis
/// análisis del mes, búsqueda, filtros y los análisis agrupados por día.
struct AnalysisHistoryView: View {
    private typealias CT = ColorTokens

    @Environment(MainNavigator.self) private var navigator: MainNavigator?
    @Environment(AppSession.self) private var session: AppSession?
    @State private var viewModel: AnalysisHistoryViewModel

    init(ranch: Ranch, cow: Cow? = nil) {
        _viewModel = State(initialValue: AnalysisHistoryViewModel(ranch: ranch, cow: cow))
    }

    var body: some View {
        VStack(spacing: 0) {
            CaetecTopBar(onBrandTap: { navigator?.goHome() })
            ScrollView {
                LazyVStack(alignment: .leading, spacing: 0) {
                    header
                    filters
                    content
                    Spacer(minLength: 20)
                }
            }
            .refreshable { await viewModel.load() }
        }
        .background(Color(hex: 0xF8F9FF).ignoresSafeArea())
        .toolbar(.hidden, for: .navigationBar)
        .navigationDestination(for: Cow.self) { cow in
            CowDetailView(ranch: viewModel.ranch, cow: cow)
        }
        .task { await viewModel.load() }
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack {
                Text("Historial de Análisis")
                    .font(.system(size: 24, weight: .bold))
                    .foregroundStyle(CT.actionPrimary)
                Spacer()
                Button {
                    Task { await viewModel.load() }
                } label: {
                    Image(systemName: "arrow.clockwise")
                        .font(.system(size: 17, weight: .medium))
                        .foregroundStyle(CT.actionPrimary)
                        .frame(width: 38, height: 38)
                        .background(Color(hex: 0xEAF6ED), in: RoundedRectangle(cornerRadius: 10))
                }
                .disabled(viewModel.isLoading)
                .accessibilityLabel("Actualizar historial de análisis")
            }
            Text("VACONES AI • Diagnósticos de\nCondición Corporal")
                .font(.system(size: 13, weight: .semibold))
                .foregroundStyle(Color(hex: 0x454B47))
            if let session, session.ranches.count > 1 {
                Menu {
                    ForEach(session.ranches) { ranch in
                        Button(ranch.name) { session.select(ranch.id) }
                    }
                } label: {
                    Text(viewModel.ranch.name)
                        .font(.system(size: 11))
                        .foregroundStyle(CT.actionPrimary)
                        .padding(.top, 5)
                }
            }
            HStack(spacing: 14) {
                Image(systemName: "chart.bar.xaxis")
                    .font(.system(size: 20))
                    .foregroundStyle(CT.actionPrimary)
                    .frame(width: 42, height: 42)
                    .background(Color(hex: 0xE5F4E5), in: RoundedRectangle(cornerRadius: 10))
                Text("\(viewModel.thisMonthCount) análisis este mes")
                    .font(.system(size: 13, weight: .bold))
                    .foregroundStyle(CT.textHeading)
                Spacer()
                Image(systemName: "chart.line.uptrend.xyaxis")
                    .font(.system(size: 17))
                    .foregroundStyle(CT.actionPrimary)
                    .frame(width: 38, height: 38)
                    .background(Color(hex: 0xEAF9EC), in: Circle())
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 14)
            .background(CT.surface, in: RoundedRectangle(cornerRadius: 12))
            .overlay(RoundedRectangle(cornerRadius: 12).strokeBorder(CT.borderDefault, lineWidth: 1))
            .padding(.top, 20)
        }
        .padding(.horizontal, 16)
        .padding(.top, 18)
        .padding(.bottom, 14)
    }

    private var filters: some View {
        VStack(alignment: .leading, spacing: 14) {
            SearchField(prompt: "Buscar (#MX-...), nombre o fecha...", text: $viewModel.searchText,
                        height: 52, cornerRadius: 12)
                .padding(.horizontal, 16)
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 7) {
                    historyChip("Todos (\(viewModel.entries.count))", .all)
                    historyChip("Esta semana", .thisWeek)
                    historyChip("● Atención requerida", .attention, alert: true)
                }
                .padding(.horizontal, 16)
            }
        }
        .padding(.bottom, 18)
    }

    private func historyChip(_ label: String, _ filter: AnalysisHistoryViewModel.Filter, alert: Bool = false) -> some View {
        let selected = viewModel.filter == filter
        let alertRed = Color(hex: 0xB53635)
        let accent = alert ? alertRed : CT.actionPrimary
        return Button {
            viewModel.filter = filter
        } label: {
            Text(label)
                .font(.system(size: 11, weight: .semibold))
                .foregroundStyle(selected ? .white : (alert ? alertRed : CT.textHeading))
                .lineLimit(1)
                .padding(.horizontal, 13)
                .padding(.vertical, 7)
                .background(selected ? accent : CT.surface, in: Capsule())
                .overlay(Capsule().strokeBorder(selected ? accent : (alert ? Color(hex: 0xE7B7B7) : CT.borderDefault),
                                                lineWidth: 1))
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(selected ? .isSelected : [])
    }

    @ViewBuilder private var content: some View {
        if viewModel.isLoading {
            VStack(spacing: 12) {
                ProgressView().tint(CT.actionPrimary).controlSize(.large)
                Text("Cargando historial…").font(.system(size: 12)).foregroundStyle(CT.textMuted)
            }
            .frame(maxWidth: .infinity, minHeight: 180)
        } else if let error = viewModel.errorMessage {
            VStack(spacing: 10) {
                Text(error).font(.system(size: 13)).foregroundStyle(CT.textHeading)
                Button("Reintentar") { Task { await viewModel.load() } }
                    .buttonStyle(PrimaryButtonStyle(fullWidth: false, height: 40, cornerRadius: 20,
                                                    font: .system(size: 14, weight: .medium)))
            }
            .frame(maxWidth: .infinity)
            .padding(24)
        } else if viewModel.sections.isEmpty {
            Text(!Validation.trimmed(viewModel.searchText).isEmpty || viewModel.filter != .all
                 ? "No hay análisis que coincidan con el filtro."
                 : "Todavía no hay análisis en este rancho.")
                .font(.system(size: 13))
                .foregroundStyle(CT.textMuted)
                .padding(.horizontal, 22)
                .padding(.vertical, 30)
        } else {
            ForEach(viewModel.sections) { section in
                HStack(spacing: 0) {
                    Image(systemName: "calendar")
                        .font(.system(size: 10))
                        .foregroundStyle(CT.textMuted)
                    Text(" \(section.title)")
                        .font(.system(size: 10, weight: .bold))
                        .foregroundStyle(Color(hex: 0x5B625D))
                    Spacer()
                    Text("\(section.entries.count) \(section.entries.count == 1 ? "registro" : "registros")")
                        .font(.system(size: 10))
                        .foregroundStyle(CT.textMuted)
                }
                .padding(.horizontal, 16)
                .padding(.top, 3)
                .padding(.bottom, 9)
                ForEach(section.entries) { entry in
                    NavigationLink(value: entry.cow) {
                        HistoryAnalysisCard(cow: entry.cow, bcs: entry.assessment.bcs, date: entry.date,
                                            ranchId: viewModel.ranch.id)
                    }
                    .buttonStyle(.plain)
                    .padding(.horizontal, 16)
                    .padding(.bottom, 10)
                }
            }
        }
    }
}

/// Fila del historial (`HistoryAnalysisCard` de Android).
struct HistoryAnalysisCard: View {
    private typealias CT = ColorTokens

    var cow: Cow
    var bcs: Double?
    var status: AnalysisStatus = .completed
    var date: Date?
    var ranchId: String?

    private let alertRed = Color(hex: 0xB53635)

    /// Etiqueta de estado igual que en Android.
    private var badge: String {
        if alert { return "● Atención" }
        switch status {
        case .completed: return (bcs ?? 0) >= 3.5 ? "● Ideal" : "● Óptimo"
        case .failed: return "● Error"
        case .notEvaluable: return "● No evaluable"
        default: return "● Pendiente"
        }
    }

    private var alert: Bool { status == .completed && (bcs.map(BCSLevel.isLow) ?? false) }

    var body: some View {
        let alert = alert
        let badgeRed = alert || status == .failed
        HStack(spacing: 0) {
            CowPhotoBox(ranchId: ranchId, cowId: cow.id, size: 46, cornerRadius: 8, iconSize: 30)
                .overlay(RoundedRectangle(cornerRadius: 8).strokeBorder(CT.borderDefault, lineWidth: 1))
            VStack(alignment: .leading, spacing: 1) {
                HStack(spacing: 4) {
                    Text(cow.displayName)
                        .font(.system(size: 13, weight: .bold))
                        .foregroundStyle(CT.textHeading)
                        .lineLimit(1)
                    Text("#\(cow.earTag)")
                        .font(.system(size: 9))
                        .foregroundStyle(CT.textMuted)
                        .lineLimit(1)
                }
                Text([cow.corralName, relative(date)].compactMap { $0 }.joined(separator: " • "))
                    .font(.system(size: 10))
                    .foregroundStyle(CT.textMuted)
                    .lineLimit(1)
            }
            .padding(.leading, 10)
            Spacer(minLength: 6)
            VStack(alignment: .trailing, spacing: 3) {
                HStack(alignment: .lastTextBaseline, spacing: 0) {
                    // Valor exacto con dos decimales (2.75, no 2.8).
                    Text(bcs.map(DisplayFormat.bcs) ?? "—")
                        .font(.system(size: 20, weight: .bold))
                        .foregroundStyle(alert ? alertRed : CT.textHeading)
                    Text(" BCS").font(.system(size: 8)).foregroundStyle(CT.textMuted)
                }
                Text(badge)
                    .font(.system(size: 9, weight: .semibold))
                    .foregroundStyle(badgeRed ? alertRed : CT.actionPrimary)
                    .padding(.horizontal, 6)
                    .padding(.vertical, 2)
                    .background(badgeRed ? Color(hex: 0xFCEBEC) : Color(hex: 0xE8F6EB), in: Capsule())
            }
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 13)
        .frame(minHeight: 80)
        .background(CT.surface)
        .overlay(alignment: .leading) {
            if alert { Rectangle().fill(alertRed).frame(width: 3) }
        }
        .clipShape(RoundedRectangle(cornerRadius: 11))
        .overlay(RoundedRectangle(cornerRadius: 11)
            .strokeBorder(alert ? Color(hex: 0xE8C2C2) : CT.borderDefault, lineWidth: 1))
    }

    private func relative(_ date: Date?) -> String? {
        guard let date else { return nil }
        let minutes = Int(Date.now.timeIntervalSince(date) / 60)
        switch minutes {
        case ..<1: return "Ahora"
        case ..<60: return "Hace \(minutes) min"
        case ..<120: return "Hace 1 hora"
        case ..<1440: return "Hace \(minutes / 60) horas"
        case ..<2880: return "Hace 1 día"
        default: return "Hace \(minutes / 1440) días"
        }
    }
}
