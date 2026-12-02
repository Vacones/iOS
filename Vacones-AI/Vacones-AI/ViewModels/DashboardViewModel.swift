//
//  DashboardViewModel.swift
//  Vacones-AI
//
//  Created by Ximena Perez Escalante on 23/11/26.
//

import Foundation
import Observation

@Observable
final class DashboardViewModel {
    /// Análisis guardado reciente con su vaca ("Últimos análisis").
    struct RecentAnalysis: Identifiable {
        let cow: Cow
        let assessment: BCSAssessment
        var id: String { assessment.id }
    }

    let ranch: Ranch

    private(set) var dashboard: RanchDashboard?
    private(set) var recent: [RecentAnalysis] = []
    private(set) var userName: String?
    private(set) var isLoading = false
    private(set) var isLoadingRecent = false
    private(set) var errorMessage: String?
    private(set) var recentError: String?
    private(set) var isSavingCorral = false
    private(set) var corralError: String?

    var corralName = ""

    /// Cuántos análisis recientes se muestran.
    private let recentLimit = 3

    private let ranchRequirement: RanchRequirementProtocol
    private let cowRequirement: CowRequirementProtocol
    private let analysisRequirement: BCSAnalysisRequirementProtocol
    private let profileRequirement: UserProfileRequirementProtocol
    private let corralRequirement: CorralRequirementProtocol

    init(ranch: Ranch,
         ranchRequirement: RanchRequirementProtocol = RanchRequirement.shared,
         cowRequirement: CowRequirementProtocol = CowRequirement.shared,
         analysisRequirement: BCSAnalysisRequirementProtocol = BCSAnalysisRequirement.shared,
         profileRequirement: UserProfileRequirementProtocol = UserProfileRequirement.shared,
         corralRequirement: CorralRequirementProtocol = CorralRequirement.shared) {
        self.ranch = ranch
        self.ranchRequirement = ranchRequirement
        self.cowRequirement = cowRequirement
        self.analysisRequirement = analysisRequirement
        self.profileRequirement = profileRequirement
        self.corralRequirement = corralRequirement
    }

    /// "Hola, Carlos" con el primer nombre, como en Android.
    var firstName: String {
        userName?.trimmingCharacters(in: .whitespaces).split(separator: " ").first.map(String.init) ?? "bienvenido"
    }

    /// Los de consulta no pueden crear corrales ni vacas.
    var canEdit: Bool { ranch.role != .viewer }

    /// Primeros pasos se muestra mientras falte un corral, una vaca o el primer análisis.
    var needsFirstSteps: Bool {
        guard let dashboard else { return false }
        return dashboard.corrals == 0 || dashboard.activeCows == 0 || dashboard.completedAnalyses == 0
    }

    func load() async {
        isLoading = dashboard == nil
        errorMessage = nil
        defer { isLoading = false }
        if let name = try? await profileRequirement.getProfile().fullName {
            userName = name
        }
        do {
            dashboard = try await ranchRequirement.getDashboard(ranchId: ranch.id)
        } catch {
            errorMessage = error.userMessage
            return
        }
        await loadRecent()
    }

    /// No hay un endpoint de análisis del rancho, así que se juntan los de cada vaca.
    func loadRecent() async {
        isLoadingRecent = recent.isEmpty
        recentError = nil
        defer { isLoadingRecent = false }
        do {
            let cows = try await cowRequirement.getCows(ranchId: ranch.id, status: nil)
            var all: [RecentAnalysis] = []
            try await withThrowingTaskGroup(of: [RecentAnalysis].self) { group in
                for cow in cows {
                    group.addTask {
                        let list = (try? await self.analysisRequirement.getAssessments(ranchId: self.ranch.id, cowId: cow.id)) ?? []
                        return list.map { RecentAnalysis(cow: cow, assessment: $0) }
                    }
                }
                for try await items in group { all += items }
            }
            recent = Array(all.sorted { ($0.assessment.date ?? .distantPast) > ($1.assessment.date ?? .distantPast) }
                .prefix(recentLimit))
        } catch {
            recentError = error.userMessage.map { _ in "No se pudieron cargar los análisis recientes." }
        }
    }

    /// Crea un corral desde Primeros pasos. Devuelve `true` si se guardó.
    func createCorral() async -> Bool {
        isSavingCorral = true
        corralError = nil
        defer { isSavingCorral = false }
        do {
            _ = try await corralRequirement.createCorral(ranchId: ranch.id, name: corralName)
            corralName = ""
            dashboard = try? await ranchRequirement.getDashboard(ranchId: ranch.id)
            return true
        } catch APIError.conflict {
            corralError = "Ya existe un corral con ese nombre."
        } catch {
            corralError = error.userMessage
        }
        return false
    }
}

extension Array where Element == BCSAssessment {
    /// Evaluaciones de la más antigua a la más reciente.
    var chronological: [BCSAssessment] {
        sorted { (DisplayFormat.date($0.assessedAt ?? $0.createdAt) ?? .distantPast)
            < (DisplayFormat.date($1.assessedAt ?? $1.createdAt) ?? .distantPast) }
    }

    var latest: BCSAssessment? { chronological.last }

    /// Diferencia entre la última y la penúltima evaluación.
    var latestDelta: Double? {
        let sorted = chronological
        guard sorted.count >= 2 else { return nil }
        return sorted[sorted.count - 1].bcs - sorted[sorted.count - 2].bcs
    }
}

extension BCSAssessment {
    var date: Date? { DisplayFormat.date(assessedAt ?? createdAt) }
}
