//
//  ColorTokens.swift
//  Vacones-AI
//
//  Created by Ximena Perez Escalante on 22/11/26.
//

import SwiftUI

/// Colores con nombre de uso. Siguen la paleta de la app de Android
/// (Forest, ForestDark, Mint, Page, Ink, Muted y OutlineSoft).
enum ColorTokens {
    private typealias P = ColorPrimitives

    // MARK: - Backgrounds & surfaces
    static let background         = P.page        // fondo de Inicio, login y configuración
    static let backgroundCool     = P.pageCool    // fondo de Mi Ganado, Analizar, Historial y Ajustes
    static let surface            = P.white       // tarjetas, hojas, campos
    static let surfaceBrand       = P.mint        // tarjetas resaltadas, círculos de íconos
    static let surfaceInfo        = P.blue50      // chip del arete, filas de ajustes
    static let surfaceMuted       = P.paleBlue    // datos dentro de tarjetas
    static let surfaceSunken      = P.blue100     // pista de barras, marcadores de foto
    static let surfaceIcon        = P.iconGreen   // fondo de íconos verdes pequeños

    // MARK: - Text & icons
    static let textPrimary        = P.ink
    static let textSecondary      = P.inkSoft     // texto secundario
    static let textTertiary       = P.muted       // marcadores, deshabilitado
    static let textBrand          = P.forest      // enlaces, títulos de marca
    static let textOnAction       = P.white       // texto sobre botones llenos
    static let textHeading        = P.ink         // títulos de pantallas y tarjetas
    static let textMuted          = P.muted       // unidades, metadatos
    static let textBrandStrong    = P.forestDark  // "PANEL VETERINARIO", logotipo

    // MARK: - Actions (buttons, toggles, links)
    static let actionPrimary      = P.forest      // botón principal
    static let actionStrong       = P.forestDark  // botón de Iniciar Sesión
    static let actionSecondary    = P.emerald700
    static let actionSubtle       = P.mint
    static let actionDestructive  = P.logoutRed
    static let actionDisabled     = P.muted

    // MARK: - Borders & dividers
    static let borderDefault      = P.outlineSoft
    static let borderStrong       = P.hairline
    static let borderBrand        = P.forest
    static let borderError        = P.red300
    static let borderSubtle       = P.outlineSoft  // contornos de tarjetas
    static let focusRing          = P.cameraRing   // anillo del botón Analizar

    // MARK: - Feedback: success ("En rango")
    static let successBackground  = P.green50
    static let successBorder      = P.green200
    static let successForeground  = P.forest
    static let successSolid       = P.emerald700
    static let successText        = P.emerald700
    static let successStrong      = P.emerald700

    // MARK: - Feedback: error ("Atención")
    static let errorBackground    = P.red100
    static let errorBorder        = P.red200
    static let errorForeground    = P.red400
    static let errorSolid         = P.red500
    static let errorStrong        = P.red500
    static let errorText          = P.red400

    // MARK: - Feedback: warning ("Revisar", "Delgada")
    static let warningBackground  = P.orange100
    static let warningBorder      = P.orange200
    static let warningForeground  = P.orange800
    static let warningSolid       = P.yellow300

    // MARK: - Feedback: attention
    static let attentionBackground = P.orange100
    static let attentionBorder     = P.orange200
    static let attentionSolid      = P.orange300
    static let attentionForeground = P.orange800
}
