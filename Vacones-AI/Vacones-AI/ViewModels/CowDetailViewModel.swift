//
//  CowDetailViewModel.swift
//  Vacones-AI
//
//  Created by Ximena Perez Escalante on 23/11/26.
//

import Foundation
import Observation

@Observable
final class CowDetailViewModel {
    let ranch: Ranch
    let cowId: String

    private(set) var cow: Cow?
    private(set) var corralName: String?
    private(set) var assessments: [BCSAssessment] = []
    private(set) var lactations: [Lactation] = []
    private(set) var corrals: [Corral] = []
    private(set) var isLoading = false
    private(set) var isSaving = false
    private(set) var errorMessage: String?

    // Formulario "Editar vaca"
    var draftEarTag = ""
    var draftName = ""
    var draftBreed = ""
    var draftCorralId: String?
    var draftNotes = ""

    private let requirement: CowRequirementProtocol
    private let corralRequirement: CorralRequirementProtocol
    private let analysisRequirement: BCSAnalysisRequirementProtocol
    private let lactationRequirement: LactationRequirementProtocol

    init(ranch: Ranch, cow: Cow,
         requirement: CowRequirementProtocol = CowRequirement.shared,
         corralRequirement: CorralRequirementProtocol = CorralRequirement.shared,
         analysisRequirement: BCSAnalysisRequirementProtocol = BCSAnalysisRequirement.shared,
         lactationRequirement: LactationRequirementProtocol = LactationRequirement.shared) {
        self.ranch = ranch
        self.cowId = cow.id
        self.cow = cow
        self.corralName = cow.corralName
        self.requirement = requirement
        self.corralRequirement = corralRequirement
        self.analysisRequirement = analysisRequirement
        self.lactationRequirement = lactationRequirement
    }

    var latest: BCSAssessment? { assessments.latest }
    var delta: Double? { assessments.latestDelta }

    var trendPoints: [BCSTrendChart.Point] {
        assessments.chronological.compactMap { a in a.date.map { BCSTrendChart.Point(date: $0, bcs: a.bcs) } }
    }

    var openLactation: Lactation? { lactations.first(where: \.isOpen) }

    /// Días en leche de la lactancia abierta.
    var daysInMilk: Int? {
        guard let open = openLactation else { return nil }
        return DisplayFormat.days(since: DisplayFormat.date(open.calvingDate))
    }

    func load() async {
        isLoading = assessments.isEmpty && lactations.isEmpty
        errorMessage = nil
        defer { isLoading = false }
        do {
            let fresh = try await requirement.getCow(ranchId: ranch.id, cowId: cowId)
            cow = fresh
            corrals = try await corralRequirement.getCorrals(ranchId: ranch.id)
            updateCorralName()
            assessments = try await analysisRequirement.getAssessments(ranchId: ranch.id, cowId: cowId)
            lactations = try await lactationRequirement.getLactations(ranchId: ranch.id, cowId: cowId)
        } catch {
            errorMessage = error.userMessage
        }
    }

    // MARK: Editar vaca

    var canSaveEdits: Bool {
        !Validation.trimmed(draftEarTag).isEmpty && !isSaving && pendingChanges != nil
    }

    /// Llena el formulario con los datos actuales de la vaca.
    func startEditing() {
        guard let cow else { return }
        draftEarTag = cow.earTag
        draftName = cow.name ?? ""
        draftBreed = cow.breed ?? ""
        draftCorralId = cow.corralId
        draftNotes = cow.notes ?? ""
        errorMessage = nil
    }

    /// Solo los campos que cambiaron; `nil` si no hay cambios.
    private var pendingChanges: UpdateCowRequest? {
        guard let cow else { return nil }
        var changes = UpdateCowRequest()
        let earTag = Validation.trimmed(draftEarTag)
        if earTag != cow.earTag { changes.earTag = earTag }
        if Validation.trimmed(draftName) != (cow.name ?? "") { changes.name = draftName }
        if Validation.trimmed(draftBreed) != (cow.breed ?? "") { changes.breed = draftBreed }
        if draftCorralId != cow.corralId, let corralId = draftCorralId { changes.corralId = corralId }
        if Validation.trimmed(draftNotes) != (cow.notes ?? "") { changes.notes = draftNotes }
        let hasChanges = changes.earTag != nil || changes.name != nil || changes.breed != nil
            || changes.corralId != nil || changes.notes != nil
        return hasChanges ? changes : nil
    }

    /// Envía `PATCH /cows/:cowId`. Devuelve `true` si se guardó.
    func saveEdits() async -> Bool {
        guard let changes = pendingChanges else { return false }
        isSaving = true
        errorMessage = nil
        defer { isSaving = false }
        do {
            cow = try await requirement.updateCow(ranchId: ranch.id, cowId: cowId, changes: changes)
            updateCorralName()
            return true
        } catch APIError.conflict {
            errorMessage = "Ya existe una vaca con ese arete en el rancho"
            return false
        } catch {
            errorMessage = error.userMessage
            return false
        }
    }

    private func updateCorralName() {
        guard let corralId = cow?.corralId else { corralName = nil; return }
        corralName = corrals.first { $0.id == corralId }?.name ?? cow?.corralName
    }

    /// Guarda el formulario completo de Android ("Editar vaca"). Devuelve `true` si se guardó.
    func save(_ form: CowForm) async -> Bool {
        isSaving = true
        errorMessage = nil
        defer { isSaving = false }
        do {
            cow = try await requirement.updateCow(ranchId: ranch.id, cowId: cowId, form: form)
            updateCorralName()
            return true
        } catch APIError.conflict {
            errorMessage = "Ya existe una vaca con ese arete en el rancho."
        } catch {
            errorMessage = error.userMessage
        }
        return false
    }

    /// Crea un corral desde el formulario y devuelve su id.
    func createCorral(named name: String) async -> String? {
        do {
            let corral = try await corralRequirement.createCorral(ranchId: ranch.id, name: name)
            corrals.append(corral)
            return corral.id
        } catch {
            errorMessage = error.userMessage
            return nil
        }
    }

    /// Evaluaciones de la más reciente a la más antigua.
    var newestFirst: [BCSAssessment] { assessments.chronological.reversed() }

    /// Edad "3a, 4m" con `ageMonths` del backend o la fecha de nacimiento.
    var ageText: String? {
        guard let cow else { return nil }
        let months = cow.ageMonths ?? cow.birthDate.flatMap { DisplayFormat.date($0) }.flatMap {
            Calendar.current.dateComponents([.month], from: $0, to: .now).month
        }
        return months.map { "\($0 / 12)a, \($0 % 12)m" }
    }

    /// Días en leche: el del backend o el de la lactancia abierta.
    var daysInMilkValue: Int? { cow?.daysInMilk ?? daysInMilk }

    func archive() async {
        errorMessage = nil
        do {
            cow = try await requirement.archiveCow(ranchId: ranch.id, cowId: cowId)
        } catch {
            errorMessage = error.userMessage
        }
    }
}
