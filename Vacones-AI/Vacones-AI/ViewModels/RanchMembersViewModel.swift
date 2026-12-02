//
//  RanchMembersViewModel.swift
//  Vacones-AI
//
//  Created by Ximena Perez Escalante on 23/11/26.
//

import Foundation
import Observation

@Observable
final class RanchMembersViewModel {
    let ranch: Ranch

    private(set) var members: [RanchMember] = []
    private(set) var isLoading = false
    private(set) var isSaving = false
    private(set) var errorMessage: String?

    var newMemberEmail = ""
    var newMemberRole: RanchRole = .worker

    /// Roles que se pueden asignar (solo hay un dueño por rancho).
    let assignableRoles: [RanchRole] = [.manager, .worker, .viewer]

    private let requirement: RanchRequirementProtocol

    init(ranch: Ranch, requirement: RanchRequirementProtocol = RanchRequirement.shared) {
        self.ranch = ranch
        self.requirement = requirement
    }

    /// Solo el dueño puede agregar miembros.
    var canManage: Bool { ranch.role == .owner }

    var canAdd: Bool { !Validation.trimmed(newMemberEmail).isEmpty && !isSaving }

    func load() async {
        isLoading = members.isEmpty
        errorMessage = nil
        defer { isLoading = false }
        do {
            members = try await requirement.getMembers(ranchId: ranch.id)
        } catch {
            errorMessage = error.userMessage
        }
    }

    func addMember() async -> Bool {
        isSaving = true
        errorMessage = nil
        defer { isSaving = false }
        do {
            _ = try await requirement.addMember(ranchId: ranch.id, email: newMemberEmail, role: newMemberRole)
            newMemberEmail = ""
            newMemberRole = .worker
            members = try await requirement.getMembers(ranchId: ranch.id)
            return true
        } catch APIError.notFound {
            errorMessage = "No existe una cuenta con ese correo"
            return false
        } catch APIError.conflict {
            errorMessage = "Esa persona ya es miembro del rancho"
            return false
        } catch {
            errorMessage = error.userMessage
            return false
        }
    }
}
