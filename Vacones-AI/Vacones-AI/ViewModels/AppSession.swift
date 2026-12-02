//
//  AppSession.swift
//  Vacones-AI
//
//  Created by Ximena Perez Escalante on 01/12/26.
//

import Foundation
import Observation

/// Ranchos del usuario y el rancho activo. Igual que `AppPreferences.selectedRanchId`
/// en Android, el rancho elegido se recuerda entre aperturas de la app.
@Observable
final class AppSession {
    private(set) var ranches: [Ranch] = []
    private(set) var isLoading = false
    private(set) var hasLoaded = false
    private(set) var errorMessage: String?

    private(set) var selectedRanchId: String? {
        didSet { UserDefaults.standard.set(selectedRanchId, forKey: Self.selectedKey) }
    }

    private static let selectedKey = "selectedRanchId"
    private let requirement: RanchRequirementProtocol

    init(requirement: RanchRequirementProtocol = RanchRequirement.shared) {
        self.requirement = requirement
        selectedRanchId = UserDefaults.standard.string(forKey: Self.selectedKey)
    }

    var selectedRanch: Ranch? { ranches.first { $0.id == selectedRanchId } }
    var hasRanch: Bool { !ranches.isEmpty }

    func load() async {
        isLoading = !hasLoaded
        errorMessage = nil
        defer { isLoading = false }
        do {
            ranches = try await requirement.getRanches()
            hasLoaded = true
            pickRanch()
        } catch {
            errorMessage = error.userMessage
        }
    }

    func select(_ ranchId: String) {
        guard ranches.contains(where: { $0.id == ranchId }) else { return }
        selectedRanchId = ranchId
    }

    /// Después de crear un rancho o aceptar una invitación: recarga y lo deja activo.
    func didJoin(ranchId: String?) async {
        if let ranchId { selectedRanchId = ranchId }
        await load()
    }

    func reset() {
        ranches = []
        hasLoaded = false
        errorMessage = nil
    }

    /// Conserva el rancho guardado si sigue existiendo; si no, el primero.
    private func pickRanch() {
        if let selectedRanchId, ranches.contains(where: { $0.id == selectedRanchId }) { return }
        selectedRanchId = ranches.first?.id
    }
}

/// Navegación entre pestañas que piden otras pantallas: "Registra una vaca" de Primeros pasos
/// abre Mi Ganado con el formulario, y "Realizar Nuevo Escaneo" abre Analizar con la vaca elegida.
@Observable
final class MainNavigator {
    var selection: AppTab = .home
    /// Vaca que Analizar debe dejar elegida al abrirse.
    var pendingScanCow: Cow?
    /// Mi Ganado debe abrir "Registrar vaca".
    var pendingNewCow = false
    /// Mi rancho e Invitaciones ocultan la barra inferior.
    var isBarHidden = false
    /// Cambia cada vez que se toca Inicio estando en otra pantalla, para volver a la raíz.
    private(set) var homeResetToken = 0

    func goHome() {
        selection = .home
        homeResetToken += 1
    }

    func scan(_ cow: Cow) {
        pendingScanCow = cow
        selection = .analyze
    }

    func registerCow() {
        pendingNewCow = true
        selection = .cattle
    }
}
