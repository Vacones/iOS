//
//  CowsViewModel.swift
//  Vacones-AI
//
//  Created by Ximena Perez Escalante on 23/11/26.
//

import Foundation
import Observation

/// Mi Ganado, igual que `CowsViewModel` de Android: búsqueda, filtros (todos, atención,
/// corral, archivadas), orden, "Mostrar más" y el formulario de registro.
@Observable
final class CowsViewModel {
    enum Filter: Hashable { case all, attention, archived }
    enum Sort: Hashable, CaseIterable {
        case latestAnalysis, name, lowestBCS

        var label: String {
            switch self {
            case .latestAnalysis: "Último análisis"
            case .name:           "Nombre"
            case .lowestBCS:      "BCS menor"
            }
        }
    }

    let ranch: Ranch

    private(set) var cows: [Cow] = []
    private(set) var archivedCows: [Cow] = []
    private(set) var corrals: [Corral] = []
    /// Evaluaciones por vaca, de la más reciente a la más antigua.
    private(set) var assessmentsByCow: [String: [BCSAssessment]] = [:]
    private(set) var failedAssessmentIds: Set<String> = []
    private(set) var isLoading = false
    private(set) var isLoadingAssessments = false
    private(set) var isSaving = false
    private(set) var errorMessage: String?
    private(set) var formError: String?
    private(set) var isCreatingCorral = false
    private(set) var corralError: String?

    var searchText = "" { didSet { visibleCount = Self.pageSize } }
    private(set) var filter: Filter = .all
    private(set) var selectedCorralId: String?
    var sort: Sort = .latestAnalysis { didSet { visibleCount = Self.pageSize } }
    private(set) var visibleCount = CowsViewModel.pageSize

    private static let pageSize = 5

    private let requirement: CowRequirementProtocol
    private let corralRequirement: CorralRequirementProtocol
    private let analysisRequirement: BCSAnalysisRequirementProtocol

    init(ranch: Ranch,
         requirement: CowRequirementProtocol = CowRequirement.shared,
         corralRequirement: CorralRequirementProtocol = CorralRequirement.shared,
         analysisRequirement: BCSAnalysisRequirementProtocol = BCSAnalysisRequirement.shared) {
        self.ranch = ranch
        self.requirement = requirement
        self.corralRequirement = corralRequirement
        self.analysisRequirement = analysisRequirement
    }

    // MARK: Lista

    func latest(for cow: Cow) -> BCSAssessment? { assessmentsByCow[cow.id]?.first }

    /// Cambio entre la última y la penúltima evaluación.
    func delta(for cow: Cow) -> Double? {
        guard let list = assessmentsByCow[cow.id], list.count > 1 else { return nil }
        return list[0].bcs - list[1].bcs
    }

    private func needsReview(_ cow: Cow) -> Bool {
        latest(for: cow).map { Cow.needsReview($0.bcs) } ?? false
    }

    var attentionCount: Int { cows.filter(needsReview).count }

    var visibleCows: [Cow] {
        let source = filter == .archived ? archivedCows : cows
        let query = Validation.trimmed(searchText).lowercased()
        let matching = source.filter { cow in
            if !query.isEmpty,
               ![cow.name, cow.earTag, cow.corralName].compactMap({ $0?.lowercased() }).contains(where: { $0.contains(query) }) {
                return false
            }
            if let selectedCorralId, cow.corralId != selectedCorralId { return false }
            if filter == .attention && !needsReview(cow) { return false }
            return true
        }
        let sortName: (Cow) -> String = { ($0.name ?? $0.earTag).lowercased() }
        switch sort {
        case .latestAnalysis:
            return matching.sorted {
                let a = latest(for: $0)?.date ?? .distantPast, b = latest(for: $1)?.date ?? .distantPast
                return a == b ? sortName($0) < sortName($1) : a > b
            }
        case .name:
            return matching.sorted { sortName($0) < sortName($1) }
        case .lowestBCS:
            return matching.sorted {
                let a = latest(for: $0)?.bcs ?? .greatestFiniteMagnitude, b = latest(for: $1)?.bcs ?? .greatestFiniteMagnitude
                return a == b ? sortName($0) < sortName($1) : a < b
            }
        }
    }

    var shownCows: [Cow] { Array(visibleCows.prefix(visibleCount)) }
    var totalForFilter: Int { filter == .archived ? archivedCows.count : cows.count }

    func setFilter(_ filter: Filter) {
        self.filter = filter
        selectedCorralId = nil
        visibleCount = Self.pageSize
    }

    func selectCorral(_ id: String) {
        selectedCorralId = id
        filter = .all
        visibleCount = Self.pageSize
    }

    func showMore() { visibleCount += Self.pageSize }

    func load() async {
        isLoading = cows.isEmpty && archivedCows.isEmpty
        errorMessage = nil
        defer { isLoading = false }
        do {
            async let active = requirement.getCows(ranchId: ranch.id, status: .active)
            async let archived = requirement.getCows(ranchId: ranch.id, status: .archived)
            async let corralList = corralRequirement.getCorrals(ranchId: ranch.id)
            cows = try await active
            archivedCows = (try? await archived) ?? []
            corrals = try await corralList
            if let selectedCorralId, !corrals.contains(where: { $0.id == selectedCorralId }) {
                self.selectedCorralId = nil
            }
        } catch {
            errorMessage = error.userMessage
            return
        }
        await loadAssessments()
    }

    /// Evaluaciones de todas las vacas (para el BCS de cada tarjeta, el filtro y el orden).
    func loadAssessments() async {
        isLoadingAssessments = true
        defer { isLoadingAssessments = false }
        var result: [String: [BCSAssessment]] = [:]
        var failed: Set<String> = []
        await withTaskGroup(of: (String, [BCSAssessment]?).self) { group in
            for cow in cows + archivedCows {
                group.addTask {
                    let list = try? await self.analysisRequirement.getAssessments(ranchId: self.ranch.id, cowId: cow.id)
                    return (cow.id, list)
                }
            }
            for await (id, list) in group {
                if let list {
                    result[id] = list.sorted { ($0.date ?? .distantPast) > ($1.date ?? .distantPast) }
                } else {
                    failed.insert(id)
                }
            }
        }
        assessmentsByCow = result
        failedAssessmentIds = failed
    }

    func refresh() async {
        await load()
    }

    /// Recarga una vaca después de editarla o analizarla.
    func replace(_ cow: Cow) {
        if let i = cows.firstIndex(where: { $0.id == cow.id }) { cows[i] = cow }
        if let i = archivedCows.firstIndex(where: { $0.id == cow.id }) { archivedCows[i] = cow }
    }

    // MARK: Registrar vaca

    func clearFormError() { formError = nil }

    /// Devuelve la vaca creada, o `nil` si no se pudo.
    func createCow(_ form: CowForm) async -> Cow? {
        isSaving = true
        formError = nil
        defer { isSaving = false }
        do {
            let cow = try await requirement.createCow(ranchId: ranch.id, form: form)
            await load()
            return cow
        } catch APIError.conflict {
            formError = "Ya existe una vaca con ese arete en el rancho."
        } catch {
            formError = error.userMessage
        }
        return nil
    }

    /// Crea un corral desde el formulario y devuelve su id.
    func createCorral(named name: String) async -> String? {
        isCreatingCorral = true
        corralError = nil
        defer { isCreatingCorral = false }
        do {
            let corral = try await corralRequirement.createCorral(ranchId: ranch.id, name: name)
            corrals.append(corral)
            return corral.id
        } catch APIError.conflict {
            corralError = "Ya existe un corral con ese nombre."
        } catch {
            corralError = error.userMessage
        }
        return nil
    }
}
