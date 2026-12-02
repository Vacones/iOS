//
//  CowPhotoStore.swift
//  Vacones-AI
//
//  Created by Ximena Perez Escalante on 26/11/26.
//

import UIKit

/// Descarga y guarda en memoria la foto de cada vaca
/// (`GET /api/ranches/:ranchId/cows/:cowId/photo`).
/// Junta las peticiones repetidas de la misma vaca y recuerda por un minuto
/// las vacas sin foto para no pedirlas en cada scroll.
actor CowPhotoStore {
    static let shared = CowPhotoStore()

    private let repository: CowRepository
    private let images = PhotoCache()
    private var missing: [String: Date] = [:]
    private var inFlight: [String: Task<UIImage?, Never>] = [:]
    private let missingTTL: TimeInterval = 60

    init(repository: CowRepository = .shared) {
        self.repository = repository
    }

    /// Foto ya descargada, sin ir a la red.
    nonisolated func cached(cowId: String) -> UIImage? {
        images[cowId]
    }

    /// Foto de la vaca, o `nil` si no tiene o falló la descarga.
    func image(ranchId: String, cowId: String) async -> UIImage? {
        if let image = images[cowId] { return image }
        if let date = missing[cowId], Date().timeIntervalSince(date) < missingTTL { return nil }
        if let task = inFlight[cowId] { return await task.value }

        let repository = repository
        let task = Task<UIImage?, Never> {
            guard let data = try? await repository.photo(ranchId: ranchId, cowId: cowId) else { return nil }
            return UIImage(data: data)
        }
        inFlight[cowId] = task
        let image = await task.value
        inFlight[cowId] = nil

        if let image {
            images[cowId] = image
            missing[cowId] = nil
        } else {
            missing[cowId] = Date()
        }
        return image
    }

    /// Olvida la foto guardada (p. ej. después de un análisis nuevo con fotos nuevas).
    func invalidate(cowId: String) {
        images[cowId] = nil
        missing[cowId] = nil
    }
}

/// NSCache ya es seguro entre hilos; este envoltorio permite leerlo sin pasar por el actor.
private final class PhotoCache: @unchecked Sendable {
    private let cache: NSCache<NSString, UIImage> = {
        let cache = NSCache<NSString, UIImage>()
        cache.countLimit = 200
        return cache
    }()

    subscript(key: String) -> UIImage? {
        get { cache.object(forKey: key as NSString) }
        set {
            if let newValue { cache.setObject(newValue, forKey: key as NSString) }
            else { cache.removeObject(forKey: key as NSString) }
        }
    }
}
