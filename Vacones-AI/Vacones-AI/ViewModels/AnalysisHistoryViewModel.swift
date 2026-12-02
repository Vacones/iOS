//
//  AnalysisHistoryViewModel.swift
//  Vacones-AI
//
//  Created by Ximena Perez Escalante on 23/11/26.
//

import Foundation
import Observation

@Observable
final class AnalysisHistoryViewModel {
    enum Filter: Hashable { case all, thisWeek, attention }

    struct Entry: Identifiable {
        let assessment: BCSAssessment
        let cow: Cow
        var id: String { assessment.id }
        var date: Date? { assessment.date }
    }

    struct Section: Identifiable {
        let title: String
        let entries: [Entry]
        var id: String { title }
    }

    let ranch: Ranch
    /// Si se da, solo muestra el historial de esa vaca.
    let cow: Cow?

    private(set) var entries: [Entry] = []
    private(set) var isLoading = false
    private(set) var errorMessage: String?

    var searchText = ""
    var filter: Filter = .all

    private let requirement: BCSAnalysisRequirementProtocol
    private let cowRequirement: CowRequirementProtocol

    init(ranch: Ranch, cow: Cow? = nil,
         requirement: BCSAnalysisRequirementProtocol = BCSAnalysisRequirement.shared,
         cowRequirement: CowRequirementProtocol = CowRequirement.shared) {
        self.ranch = ranch
        self.cow = cow
        self.requirement = requirement
        self.cowRequirement = cowRequirement
    }

    var thisMonthCount: Int {
        entries.filter { $0.date.map { Calendar.current.isDate($0, equalTo: .now, toGranularity: .month) } ?? false }.count
    }

    var attentionCount: Int { entries.filter { BCSLevel.isLow($0.assessment.bcs) }.count }

    var filtered: [Entry] {
        let query = Validation.trimmed(searchText).lowercased()
        // "Esta semana" empieza el lunes, como en Android.
        var calendar = Calendar(identifier: .gregorian)
        calendar.firstWeekday = 2
        let weekAgo = calendar.dateInterval(of: .weekOfYear, for: .now)?.start ?? .distantPast
        return entries.filter { entry in
            switch filter {
            case .all: break
            case .thisWeek: guard let date = entry.date, date >= weekAgo else { return false }
            case .attention: guard BCSLevel.isLow(entry.assessment.bcs) else { return false }
            }
            guard !query.isEmpty else { return true }
            return [entry.cow.name, entry.cow.earTag, entry.cow.corralName, DisplayFormat.shortDate(entry.date),
                    entry.date.map { $0.formatted(.dateTime.day().month(.wide).year().locale(Locale(identifier: "es_MX"))) }]
                .compactMap { $0?.lowercased() }
                .contains { $0.contains(query) }
        }
    }

    /// Agrupado por día, del más reciente al más antiguo.
    var sections: [Section] {
        let grouped = Dictionary(grouping: filtered) { entry in
            entry.date.map { Calendar.current.startOfDay(for: $0) } ?? .distantPast
        }
        return grouped.keys.sorted(by: >).map { day in
            Section(title: day == .distantPast ? "SIN FECHA" : DisplayFormat.historyGroupTitle(day),
                    entries: (grouped[day] ?? []).sorted { ($0.date ?? .distantPast) > ($1.date ?? .distantPast) })
        }
    }

    /// No hay un endpoint del rancho completo, así que se piden las evaluaciones vaca por vaca.
    func load() async {
        isLoading = entries.isEmpty
        errorMessage = nil
        defer { isLoading = false }
        do {
            let cows: [Cow]
            if let cow {
                cows = [cow]
            } else {
                cows = try await cowRequirement.getCows(ranchId: ranch.id, status: nil)
            }
            var result: [Entry] = []
            try await withThrowingTaskGroup(of: [Entry].self) { group in
                for cow in cows {
                    group.addTask {
                        let list = try await self.requirement.getAssessments(ranchId: self.ranch.id, cowId: cow.id)
                        return list.map { Entry(assessment: $0, cow: cow) }
                    }
                }
                for try await items in group { result += items }
            }
            entries = result
        } catch {
            errorMessage = error.userMessage
        }
    }
}
