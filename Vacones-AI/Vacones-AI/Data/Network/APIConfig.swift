//
//  APIConfig.swift
//  Vacones-AI
//
//  Created by Ximena Perez Escalante on 23/11/26.
//

import Foundation

/// Configuración de los servicios a los que se conecta la app.
enum APIConfig {
    /// Backend en Node.js desplegado en Railway. Es el que está conectado al modelo BCS
    /// en AWS (Lambda + fotos en S3), así que el análisis BCS solo funciona contra él.
    static let remoteURL = URL(string: "https://backend-production-1e9754f9.up.railway.app")!

    /// Backend local (`npm run dev`). En el simulador, 127.0.0.1 
    /// Para predecir BCS necesita el contenedor del modelo en 127.0.0.1:8000.
    static let localURL = URL(string: "http://127.0.0.1:3000")!

    static let baseURL = remoteURL

    /// Reglas de las fotos de un análisis BCS (iguales a las del backend).
    static let photosPerAnalysis = 3
    static let maxPhotoBytes = 15 * 1024 * 1024

    /// Longitud mínima y máxima de contraseña que acepta el backend.
    static let passwordMinLength = 12
    static let passwordMaxLength = 128
}
