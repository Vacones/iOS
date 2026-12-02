//
//  SetupViewModel.swift
//  Vacones-AI
//
//  Created by Ximena Perez Escalante on 01/12/26.
//

import Foundation
import Observation

/// Configuración del rancho para cuentas sin rancho, igual que `SetupViewModel` de Android:
/// elegir (crear o unirse) → nombre del rancho → primer corral → primera vaca → listo.
@Observable
final class SetupViewModel {
    enum Step { case choose, createRanch, join, corral, cow, done }

    private(set) var step: Step = .choose
    private(set) var working = false
    private(set) var errorMessage: String?
    private(set) var ranch: Ranch?
    private(set) var corral: Corral?
    private(set) var cow: Cow?

    var ranchName = ""
    var corralName = ""
    var cowEarTag = ""
    var cowName = ""

    private let ranchRequirement: RanchRequirementProtocol
    private let corralRequirement: CorralRequirementProtocol
    private let cowRequirement: CowRequirementProtocol

    init(ranchRequirement: RanchRequirementProtocol = RanchRequirement.shared,
         corralRequirement: CorralRequirementProtocol = CorralRequirement.shared,
         cowRequirement: CowRequirementProtocol = CowRequirement.shared) {
        self.ranchRequirement = ranchRequirement
        self.corralRequirement = corralRequirement
        self.cowRequirement = cowRequirement
    }

    func go(to step: Step) {
        errorMessage = nil
        self.step = step
    }

    /// Regresa un paso. `false` si ya no hay a dónde regresar.
    func back() -> Bool {
        guard !working else { return true }
        switch step {
        case .createRanch, .join:
            go(to: .choose)
            return true
        default:
            return false
        }
    }

    func createRanch() async {
        await run {
            let created = try await self.ranchRequirement.createRanch(name: self.ranchName,
                                                                      timezone: TimeZone.current.identifier)
            self.ranch = created
            self.step = .corral
        }
    }

    func createCorral() async {
        guard let ranch else { return }
        await run(conflict: "Ya existe un corral con ese nombre") {
            self.corral = try await self.corralRequirement.createCorral(ranchId: ranch.id, name: self.corralName)
            self.step = .cow
        }
    }

    func createCow() async {
        guard let ranch else { return }
        await run(conflict: "Ya existe una vaca con ese arete en el rancho") {
            self.cow = try await self.cowRequirement.createCow(ranchId: ranch.id, earTag: self.cowEarTag,
                                                                name: self.cowName, breed: Cow.defaultBreed,
                                                                corralId: self.corral?.id, notes: nil)
            self.step = .done
        }
    }

    private func run(conflict: String? = nil, _ work: () async throws -> Void) async {
        working = true
        errorMessage = nil
        defer { working = false }
        do {
            try await work()
        } catch APIError.conflict where conflict != nil {
            errorMessage = conflict
        } catch {
            errorMessage = error.userMessage
        }
    }
}
