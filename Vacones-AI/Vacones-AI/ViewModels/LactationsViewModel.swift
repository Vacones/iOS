//
//  LactationsViewModel.swift
//  Vacones-AI
//
//  Created by Ximena Perez Escalante on 23/11/26.
//

import Foundation
import Observation

@Observable
final class LactationsViewModel {
    let ranch: Ranch
    let cow: Cow

    private(set) var lactations: [Lactation] = []
    private(set) var isLoading = false
    private(set) var isSaving = false
    private(set) var errorMessage: String?

    var calvingDate = Date()
    var endDate = Date()

    private let requirement: LactationRequirementProtocol

    init(ranch: Ranch, cow: Cow, requirement: LactationRequirementProtocol = LactationRequirement.shared) {
        self.ranch = ranch
        self.cow = cow
        self.requirement = requirement
    }

    /// De la más reciente a la más antigua.
    var sorted: [Lactation] {
        lactations.sorted { $0.calvingDate > $1.calvingDate }
    }

    var openLactation: Lactation? { lactations.first(where: \.isOpen) }

    /// Número de lactancia (1 = la primera).
    func number(of lactation: Lactation) -> Int {
        (lactations.sorted { $0.calvingDate < $1.calvingDate }.firstIndex { $0.id == lactation.id } ?? 0) + 1
    }

    func daysInMilk(_ lactation: Lactation) -> Int? {
        let end = DisplayFormat.date(lactation.endedOn) ?? .now
        return DisplayFormat.days(since: DisplayFormat.date(lactation.calvingDate), until: end)
    }

    func load() async {
        isLoading = lactations.isEmpty
        errorMessage = nil
        defer { isLoading = false }
        do {
            lactations = try await requirement.getLactations(ranchId: ranch.id, cowId: cow.id)
        } catch {
            errorMessage = error.userMessage
        }
    }

    func startLactation() async -> Bool {
        isSaving = true
        errorMessage = nil
        defer { isSaving = false }
        do {
            lactations.append(try await requirement.startLactation(ranchId: ranch.id, cowId: cow.id, calvingDate: calvingDate))
            calvingDate = Date()
            return true
        } catch APIError.conflict {
            errorMessage = "Esta vaca ya tiene una lactancia abierta"
            return false
        } catch {
            errorMessage = error.userMessage
            return false
        }
    }

    func endOpenLactation() async -> Bool {
        guard let open = openLactation else { return false }
        isSaving = true
        errorMessage = nil
        defer { isSaving = false }
        do {
            let ended = try await requirement.endLactation(ranchId: ranch.id, cowId: cow.id,
                                                           lactationId: open.id, endedOn: endDate)
            if let index = lactations.firstIndex(where: { $0.id == ended.id }) { lactations[index] = ended }
            endDate = Date()
            return true
        } catch {
            errorMessage = error.userMessage
            return false
        }
    }
}
