//
//  APIConfig.swift
//  Vacones-AI
//
//  Created by Ximena Perez Escalante on 23/11/26.
//

import Foundation

/// Configuración de los servicios a los que se conecta la app.
enum APIConfig {
    /// Backend en Node.js. En el simulador, 127.0.0.1 apunta a tu Mac.
    static let baseURL = URL(string: "http://127.0.0.1:3000")!

    /// Reglas de las fotos de un análisis BCS (iguales a las del backend).
    static let photosPerAnalysis = 3
    static let maxPhotoBytes = 15 * 1024 * 1024

    /// Longitud mínima y máxima de contraseña que acepta el backend.
    static let passwordMinLength = 12
    static let passwordMaxLength = 128
}
