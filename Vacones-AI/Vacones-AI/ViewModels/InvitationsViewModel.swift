//
//  InvitationsViewModel.swift
//  Vacones-AI
//
//  Created by Ximena Perez Escalante on 01/12/26.
//

import Foundation
import Observation

/// Invitaciones recibidas y enviadas, igual que `InvitationViewModel` de Android.
@Observable
final class InvitationsViewModel {
    private(set) var inbox: [Invitation] = []
    private(set) var ranches: [Ranch] = []
    private(set) var sent: [SentInvitation] = []
    private(set) var selectedRanchId: String?
    private(set) var isLoading = true
    private(set) var workingId: String?
    private(set) var isSending = false
    private(set) var errorMessage: String?
    private(set) var sendError: String?
    private(set) var sentNotice: String?

    var inviteEmail = ""
    var inviteRole: RanchRole = .worker

    private let repository: InvitationRepository
    private let ranchRequirement: RanchRequirementProtocol

    init(repository: InvitationRepository = .shared,
         ranchRequirement: RanchRequirementProtocol = RanchRequirement.shared,
         selectedRanchId: String? = UserDefaults.standard.string(forKey: "selectedRanchId")) {
        self.repository = repository
        self.ranchRequirement = ranchRequirement
        self.selectedRanchId = selectedRanchId
    }

    var selectedRanch: Ranch? { ranches.first { $0.id == selectedRanchId } }
    var inviterRanches: [Ranch] { ranches.filter { $0.role == .owner || $0.role == .manager } }
    var canInvite: Bool { selectedRanch?.role == .owner || selectedRanch?.role == .manager }
    /// El dueño puede invitar encargados; el encargado solo trabajadores y consulta.
    var assignableRoles: [RanchRole] { selectedRanch?.role == .owner ? [.worker, .manager, .viewer] : [.worker, .viewer] }

    func load() async {
        isLoading = true
        errorMessage = nil
        defer { isLoading = false }
        do {
            inbox = try await repository.inbox()
            ranches = try await ranchRequirement.getRanches()
            if selectedRanch == nil || !canInvite {
                selectedRanchId = inviterRanches.first?.id ?? ranches.first?.id
            }
            sent = (canInvite && selectedRanchId != nil) ? (try await repository.sent(ranchId: selectedRanchId!)) : []
        } catch {
            errorMessage = error.userMessage.map { _ in "No se pudieron cargar las invitaciones." }
        }
    }

    func selectRanch(_ id: String) async {
        selectedRanchId = id
        sent = []
        sentNotice = nil
        await load()
    }

    func prepareInvite() {
        inviteEmail = ""
        inviteRole = .worker
        sendError = nil
    }

    /// `true` si se envió.
    func send() async -> Bool {
        guard let ranch = selectedRanch, canInvite else {
            sendError = "Tu rol no permite enviar esa invitación."
            return false
        }
        isSending = true
        sendError = nil
        sentNotice = nil
        defer { isSending = false }
        do {
            try await repository.send(ranchId: ranch.id, email: inviteEmail, role: inviteRole)
            sentNotice = "Invitación enviada. La persona la verá en su aplicación."
            sent = (try? await repository.sent(ranchId: ranch.id)) ?? sent
            return true
        } catch APIError.notFound {
            sendError = "Esa persona debe registrarse primero."
        } catch APIError.conflict {
            sendError = "Ya pertenece al rancho o tiene una invitación pendiente."
        } catch APIError.forbidden {
            sendError = "Tu rol no permite invitar a esa persona."
        } catch APIError.validation(let message) {
            sendError = message
        } catch {
            sendError = "No se pudo enviar la invitación."
        }
        return false
    }

    /// Devuelve el rancho al que se unió, o `nil` si falló.
    func accept(_ invitation: Invitation) async -> String? {
        guard workingId == nil else { return nil }
        workingId = invitation.id
        errorMessage = nil
        defer { workingId = nil }
        do {
            let answer = try await repository.accept(id: invitation.id)
            inbox.removeAll { $0.id == invitation.id }
            UserDefaults.standard.set(answer.ranchId, forKey: "selectedRanchId")
            return answer.ranchId
        } catch APIError.notFound {
            errorMessage = "La invitación ya no está disponible. Actualiza la lista."
        } catch APIError.conflict {
            errorMessage = "Ya perteneces a ese rancho. Actualiza la lista."
        } catch {
            errorMessage = "No se pudo responder a la invitación."
        }
        return nil
    }

    func decline(_ invitation: Invitation) async {
        guard workingId == nil else { return }
        workingId = invitation.id
        errorMessage = nil
        defer { workingId = nil }
        do {
            _ = try await repository.decline(id: invitation.id)
            inbox.removeAll { $0.id == invitation.id }
        } catch {
            errorMessage = "No se pudo responder a la invitación."
        }
    }
}

extension RanchRole {
    /// Recibe el rol como texto del backend.
    static func label(_ raw: String) -> String {
        RanchRole(rawValue: raw.lowercased())?.displayName ?? raw.capitalized
    }
}
