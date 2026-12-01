//
//  BCSAnalysisViewModel.swift
//  Vacones-AI
//
//  Created by Ximena Perez Escalante on 23/11/26.
//

import Foundation
import Observation
import UIKit

/// Analizar, igual que `AnalysisViewModel` de Android: elegir la vaca, juntar 3 fotos
/// (cámara o galería), analizar con IA, ver el resultado y guardarlo en la ficha.
@Observable
final class BCSAnalysisViewModel {
    enum Phase {
        case capturing
        case analyzing
        case result(PredictionResponse)
    }

    let ranch: Ranch

    private(set) var cows: [Cow] = []
    private(set) var corrals: [Corral] = []
    var selectedCowId: String? { didSet { if oldValue != selectedCowId { lactationDays = nil } } }
    private(set) var photos: [UIImage] = []
    var source: CaptureSource = .camera
    private(set) var phase: Phase = .capturing
    private(set) var isSaving = false
    private(set) var isLoadingCows = false
    private(set) var errorMessage: String?
    /// BCS guardado en la ficha del análisis actual.
    private(set) var savedAssessment: BCSAssessment?
    var showsSaveConfirmation = false
    private(set) var lactationDays: Int?
    private(set) var isLoadingLactation = false
    private(set) var isCreatingCow = false
    private(set) var cowFormError: String?
    var notes = ""

    let requiredPhotos = APIConfig.photosPerAnalysis

    private let requirement: BCSAnalysisRequirementProtocol
    private let cowRequirement: CowRequirementProtocol
    private let corralRequirement: CorralRequirementProtocol
    private let lactationRequirement: LactationRequirementProtocol

    /// Si se abre desde la ficha de una vaca, llega ya seleccionada.
    init(ranch: Ranch, cow: Cow? = nil,
         requirement: BCSAnalysisRequirementProtocol = BCSAnalysisRequirement.shared,
         cowRequirement: CowRequirementProtocol = CowRequirement.shared,
         corralRequirement: CorralRequirementProtocol = CorralRequirement.shared,
         lactationRequirement: LactationRequirementProtocol = LactationRequirement.shared) {
        self.ranch = ranch
        self.requirement = requirement
        self.cowRequirement = cowRequirement
        self.corralRequirement = corralRequirement
        self.lactationRequirement = lactationRequirement
        if let cow {
            cows = [cow]
            selectedCowId = cow.id
        }
    }

    var selectedCow: Cow? { cows.first { $0.id == selectedCowId } }
    var remainingPhotos: Int { max(0, requiredPhotos - photos.count) }
    var canAnalyze: Bool { selectedCowId != nil && photos.count == requiredPhotos }
    var isSaved: Bool { savedAssessment != nil }

    /// Lo que falta para poder analizar, o `nil` si todo está listo.
    var missingRequirement: String? {
        if selectedCowId == nil { return "Selecciona la vaca que vas a analizar." }
        if remainingPhotos > 0 {
            return remainingPhotos == 1 ? "Falta 1 foto de la misma vaca." : "Faltan \(remainingPhotos) fotos de la misma vaca."
        }
        return nil
    }

    var isBusy: Bool {
        if case .analyzing = phase { return true }
        return isSaving
    }

    var prediction: PredictionResponse? {
        if case .result(let response) = phase { return response }
        return nil
    }

    func loadCows() async {
        isLoadingCows = cows.count <= 1
        defer { isLoadingCows = false }
        do {
            let list = try await cowRequirement.getCows(ranchId: ranch.id, status: .active)
            cows = list
            if let selectedCowId, !list.contains(where: { $0.id == selectedCowId }) { self.selectedCowId = nil }
            corrals = (try? await corralRequirement.getCorrals(ranchId: ranch.id)) ?? corrals
        } catch {
            errorMessage = error.userMessage
        }
    }

    /// Deja elegida la vaca que llegó desde su ficha o desde la configuración.
    func prepare(for cow: Cow) {
        if !cows.contains(where: { $0.id == cow.id }) { cows.insert(cow, at: 0) }
        reset()
        selectedCowId = cow.id
    }

    func addPhoto(_ image: UIImage, from source: CaptureSource) {
        guard photos.count < requiredPhotos else { return }
        photos.append(image)
        self.source = source
        errorMessage = nil
    }

    func removePhoto(at index: Int) {
        guard photos.indices.contains(index) else { return }
        photos.remove(at: index)
    }

    func showError(_ message: String) { errorMessage = message }

    func analyze() async {
        if let missing = missingRequirement {
            errorMessage = missing
            return
        }
        guard let cowId = selectedCowId else { return }
        errorMessage = nil
        phase = .analyzing
        do {
            let jpegs = try photos.map { try BCSAnalysisRequirement.jpegData(from: $0) }
            let response = try await requirement.runAnalysis(ranchId: ranch.id, cowId: cowId,
                                                             source: source, jpegs: jpegs)
            phase = .result(response)
            await CowPhotoStore.shared.invalidate(cowId: cowId)
            await loadLactation()
        } catch {
            errorMessage = error.userMessage
            phase = .capturing
        }
    }

    /// Días en leche para la ficha del resultado.
    private func loadLactation() async {
        guard let cow = selectedCow else { return }
        if let days = cow.daysInMilk { lactationDays = days; return }
        isLoadingLactation = true
        defer { isLoadingLactation = false }
        let list = (try? await lactationRequirement.getLactations(ranchId: ranch.id, cowId: cow.id)) ?? []
        if let open = list.first(where: \.isOpen) {
            lactationDays = DisplayFormat.days(since: DisplayFormat.date(open.calvingDate))
        }
    }

    /// Guarda el BCS en la ficha de la vaca.
    func confirm() async {
        guard case .result(let response) = phase, savedAssessment == nil else { return }
        isSaving = true
        errorMessage = nil
        defer { isSaving = false }
        do {
            savedAssessment = try await requirement.confirm(ranchId: ranch.id, analysisId: response.analysis.id,
                                                            notes: notes)
            showsSaveConfirmation = true
        } catch {
            errorMessage = error.userMessage
        }
    }

    func reset() {
        photos = []
        notes = ""
        errorMessage = nil
        savedAssessment = nil
        lactationDays = nil
        phase = .capturing
    }

    // MARK: "+ Nuevo" (registrar vaca desde Analizar)

    func createCow(_ form: CowForm) async -> Bool {
        isCreatingCow = true
        cowFormError = nil
        defer { isCreatingCow = false }
        do {
            let cow = try await cowRequirement.createCow(ranchId: ranch.id, form: form)
            cows.insert(cow, at: 0)
            selectedCowId = cow.id
            return true
        } catch APIError.conflict {
            cowFormError = "Ya existe una vaca con ese arete en el rancho."
        } catch {
            cowFormError = error.userMessage
        }
        return false
    }

    func createCorral(named name: String) async -> String? {
        do {
            let corral = try await corralRequirement.createCorral(ranchId: ranch.id, name: name)
            corrals.append(corral)
            return corral.id
        } catch {
            cowFormError = error.userMessage
            return nil
        }
    }
}
