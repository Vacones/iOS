//
//  APIIntegrationTests.swift
//  Vacones-AITests
//
//  Created by Ximena Perez Escalante on 23/11/26.
//

import XCTest
import UIKit
@testable import Vacones_AI

/// Recorre la colección "Vacones local" de Postman usando la capa Domain de la app.
/// Necesita el backend corriendo en http://127.0.0.1:3000 (se omite si no responde).
/// Crea datos de prueba (cuentas, rancho, vaca) en la base de desarrollo, igual que la colección.
@MainActor
final class APIIntegrationTests: XCTestCase {

    override func setUp() async throws {
        do {
            _ = try await UserLoginRequirement.shared.checkServer()
        } catch {
            throw XCTSkip("Backend local no disponible: \(error.localizedDescription)")
        }
        TokenStore.shared.clear()
    }

    override func tearDown() async throws {
        TokenStore.shared.clear()
    }

    func testFullCollectionFlow() async throws {
        let stamp = UUID().uuidString.prefix(8).lowercased()
        let email = "ios.\(stamp)@vacones.test"
        let otherEmail = "ios.other.\(stamp)@vacones.test"
        var password = "ClaveDePrueba-2026!"

        // 1. Salud y autenticación
        let health = try await UserLoginRequirement.shared.checkServer()
        XCTAssertEqual(health.database, "ok")

        let registered = try await UserSignUpRequirement.shared.signUp(
            fullName: "Jacob Prueba", email: email, password: password, confirmPassword: password)
        XCTAssertTrue(UserLoginRequirement.shared.isLoggedIn)

        let loggedIn = try await UserLoginRequirement.shared.login(email: email, password: password)
        XCTAssertEqual(loggedIn.id, registered.id)

        let me = try await UserProfileRequirement.shared.getProfile()
        XCTAssertEqual(me.email, email)

        let updatedMe = try await UserProfileRequirement.shared.updateProfile(fullName: "Jacob Prueba Actualizado", email: nil)
        XCTAssertEqual(updatedMe.fullName, "Jacob Prueba Actualizado")

        // 2. Ranchos y miembros
        _ = try await RanchRequirement.shared.getRanches()
        let ranch = try await RanchRequirement.shared.createRanch(name: "Rancho de Prueba", timezone: "America/Mexico_City")
        let renamed = try await RanchRequirement.shared.updateRanch(ranchId: ranch.id, name: "Rancho de Prueba Actualizado", timezone: nil)
        XCTAssertEqual(renamed.name, "Rancho de Prueba Actualizado")
        let myRanches = try await RanchRequirement.shared.getRanches()
        XCTAssertEqual(myRanches.first { $0.id == ranch.id }?.role, .owner)

        // Registrar otra cuenta con el repositorio sin perder el token propio
        let myToken = TokenStore.shared.token
        _ = try await UserSignUpRequirement.shared.signUp(
            fullName: "Otra Prueba", email: otherEmail, password: password, confirmPassword: password)
        TokenStore.shared.token = myToken

        let membership = try await RanchRequirement.shared.addMember(ranchId: ranch.id, email: otherEmail, role: .viewer)
        XCTAssertEqual(membership.role, .viewer)
        let members = try await RanchRequirement.shared.getMembers(ranchId: ranch.id)
        XCTAssertEqual(members.count, 2)

        // 3. Corrales y vacas
        _ = try await CorralRequirement.shared.getCorrals(ranchId: ranch.id)
        let corral = try await CorralRequirement.shared.createCorral(ranchId: ranch.id, name: "Corral Norte")
        let corral1 = try await CorralRequirement.shared.renameCorral(ranchId: ranch.id, corralId: corral.id, name: "Corral Norte 1")
        XCTAssertEqual(corral1.name, "Corral Norte 1")

        let cow = try await CowRequirement.shared.createCow(ranchId: ranch.id, earTag: "1204", name: "Vaca de prueba",
                                                           breed: "Holstein", corralId: corral.id, notes: "Registro de prueba")
        let activeCows = try await CowRequirement.shared.getCows(ranchId: ranch.id, status: .active)
        XCTAssertEqual(activeCows.first?.corralName, "Corral Norte 1")
        let fetchedCow = try await CowRequirement.shared.getCow(ranchId: ranch.id, cowId: cow.id)
        XCTAssertEqual(fetchedCow.earTag, "1204")
        var changes = UpdateCowRequest()
        changes.name = "Vaca 1204 actualizada"
        changes.notes = "Revisada hoy"
        let updatedCow = try await CowRequirement.shared.updateCow(ranchId: ranch.id, cowId: cow.id, changes: changes)
        XCTAssertEqual(updatedCow.notes, "Revisada hoy")

        // 4. Lactancias
        _ = try await LactationRequirement.shared.getLactations(ranchId: ranch.id, cowId: cow.id)
        let calving = DateComponents(calendar: .current, year: 2026, month: 10, day: 1).date!
        let lactation = try await LactationRequirement.shared.startLactation(ranchId: ranch.id, cowId: cow.id, calvingDate: calving)
        XCTAssertTrue(lactation.isOpen)
        let end = DateComponents(calendar: .current, year: 2026, month: 11, day: 17).date!
        let ended = try await LactationRequirement.shared.endLactation(ranchId: ranch.id, cowId: cow.id,
                                                                       lactationId: lactation.id, endedOn: end)
        XCTAssertFalse(ended.isOpen)

        // 5. Análisis, fotos y BCS
        let bcs = BCSAnalysisRequirement.shared
        _ = try await bcs.getAnalyses(ranchId: ranch.id, cowId: cow.id)
        let analysis = try await bcs.startAnalysis(ranchId: ranch.id, cowId: cow.id, source: .gallery)
        XCTAssertEqual(analysis.status, .created)
        let fetchedAnalysis = try await bcs.getAnalysis(ranchId: ranch.id, analysisId: analysis.id)
        XCTAssertEqual(fetchedAnalysis.id, analysis.id)

        XCTAssertThrowsError(try BCSAnalysisRequirement.validatePhotos([Data("no".utf8)]))
        let photos = try (0..<3).map { _ in try BCSAnalysisRequirement.jpegData(from: Self.samplePhoto()) }
        let upload = try await bcs.uploadPhotos(ranchId: ranch.id, analysisId: analysis.id, jpegs: photos)
        XCTAssertEqual(upload.status, .uploaded)
        XCTAssertEqual(upload.photoKeys.count, 3)

        do {
            let prediction = try await bcs.predict(ranchId: ranch.id, analysisId: analysis.id)
            if prediction.analysis.status == .completed {
                XCTAssertNotNil(prediction.analysis.predictedBcs)
                let assessment = try await bcs.confirm(ranchId: ranch.id, analysisId: analysis.id,
                                                       notes: "Evaluación confirmada por el usuario")
                XCTAssertEqual(assessment.bcs, prediction.analysis.predictedBcs)
                let assessments = try await bcs.getAssessments(ranchId: ranch.id, cowId: cow.id)
                XCTAssertEqual(assessments.count, 1)
                _ = try await RanchRequirement.shared.getDashboard(ranchId: ranch.id)
            } else {
                print("Predicción sin BCS: \(prediction.analysis.status)")
            }
        } catch APIError.server(let status, _) where status == 502 || status == 503 {
            // Microservicio BCS apagado: el análisis queda "failed" y confirmar debe dar 409.
            await assertError(.conflict) { _ = try await bcs.confirm(ranchId: ranch.id, analysisId: analysis.id, notes: nil) }
        }
        let dashboard = try await RanchRequirement.shared.getDashboard(ranchId: ranch.id)
        XCTAssertEqual(dashboard.activeCows, 1)
        XCTAssertEqual(dashboard.corrals, 1)

        // 6. Comprobaciones de errores
        await assertError(.conflict) {
            _ = try await CowRequirement.shared.createCow(ranchId: ranch.id, earTag: "1204")
        }
        await assertError(.notFound) {
            _ = try await RanchRequirement.shared.getDashboard(ranchId: "00000000-0000-4000-8000-000000000000")
        }
        let savedToken = TokenStore.shared.token
        TokenStore.shared.token = "token-inventado"
        await assertError(.unauthorized) { _ = try await UserProfileRequirement.shared.getProfile() }
        TokenStore.shared.clear()
        await assertError(.unauthorized) { _ = try await UserProfileRequirement.shared.getProfile() }
        TokenStore.shared.token = savedToken

        // 7. Cambio de contraseña
        await assertError(.unauthorized) {
            try await UserProfileRequirement.shared.changePassword(current: "incorrecta", new: "ClaveNuevaDePrueba-2026!")
        }
        try await UserProfileRequirement.shared.changePassword(current: password, new: "ClaveNuevaDePrueba-2026!")
        password = "ClaveNuevaDePrueba-2026!"
        _ = try await UserLoginRequirement.shared.login(email: email, password: password)
    }

    // MARK: Ayudas

    private enum Kind { case conflict, notFound, unauthorized }

    private func assertError(_ kind: Kind, file: StaticString = #filePath, line: UInt = #line,
                             _ block: () async throws -> Void) async {
        do {
            try await block()
            XCTFail("Se esperaba un error \(kind)", file: file, line: line)
        } catch let error as APIError {
            switch (kind, error) {
            case (.conflict, .conflict), (.notFound, .notFound), (.unauthorized, .unauthorized): break
            default: XCTFail("Error inesperado: \(error)", file: file, line: line)
            }
        } catch {
            XCTFail("Error inesperado: \(error)", file: file, line: line)
        }
    }

    private static func samplePhoto() -> UIImage {
        UIGraphicsImageRenderer(size: CGSize(width: 64, height: 64)).image { context in
            UIColor.brown.setFill()
            context.fill(CGRect(x: 0, y: 0, width: 64, height: 64))
        }
    }
}
