//
//  CorralsViewModel.swift
//  Vacones-AI
//
//  Created by Ximena Perez Escalante on 23/11/26.
//

import Foundation
import Observation

@Observable
final class CorralsViewModel {
    let ranch: Ranch

    private(set) var corrals: [Corral] = []
    private(set) var cowCounts: [String: Int] = [:]
    private(set) var isLoading = false
    private(set) var isSaving = false
    private(set) var errorMessage: String?

    /// Nombre del formulario (nuevo corral o renombrar).
    var draftName = ""
    /// Corral que se está renombrando; `nil` si se crea uno nuevo.
    private(set) var editing: Corral?

    private let requirement: CorralRequirementProtocol
    private let cowRequirement: CowRequirementProtocol

    init(ranch: Ranch,
         requirement: CorralRequirementProtocol = CorralRequirement.shared,
         cowRequirement: CowRequirementProtocol = CowRequirement.shared) {
        self.ranch = ranch
        self.requirement = requirement
        self.cowRequirement = cowRequirement
    }

    var canSave: Bool { !Validation.trimmed(draftName).isEmpty && !isSaving }

    func load() async {
        isLoading = corrals.isEmpty
        errorMessage = nil
        defer { isLoading = false }
        do {
            corrals = try await requirement.getCorrals(ranchId: ranch.id)
                .sorted { $0.name.localizedStandardCompare($1.name) == .orderedAscending }
            let cows = try await cowRequirement.getCows(ranchId: ranch.id, status: .active)
            cowCounts = Dictionary(grouping: cows.compactMap(\.corralId), by: { $0 }).mapValues(\.count)
        } catch {
            errorMessage = error.userMessage
        }
    }

    func startCreating() {
        editing = nil
        draftName = ""
    }

    func startRenaming(_ corral: Corral) {
        editing = corral
        draftName = corral.name
    }

    func save() async -> Bool {
        isSaving = true
        errorMessage = nil
        defer { isSaving = false }
        do {
            if let editing {
                let updated = try await requirement.renameCorral(ranchId: ranch.id, corralId: editing.id, name: draftName)
                if let index = corrals.firstIndex(where: { $0.id == updated.id }) { corrals[index] = updated }
            } else {
                corrals.append(try await requirement.createCorral(ranchId: ranch.id, name: draftName))
            }
            draftName = ""
            editing = nil
            return true
        } catch APIError.conflict {
            errorMessage = "Ya existe un corral con ese nombre"
            return false
        } catch {
            errorMessage = error.userMessage
            return false
        }
    }
}
