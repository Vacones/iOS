//
//  ColorPrimitives.swift
//  Vacones-AI
//
//  Created by Ximena Perez Escalante on 22/11/26.
//

import SwiftUI

/// Paleta base. Los valores son los mismos que usa la app de Android
/// (`ui/theme/Color.kt` y los colores fijos de cada pantalla).
enum ColorPrimitives {
    // Paleta principal de Android
    static let forest      = Color(hex: 0x285C2B)   // Forest
    static let forestDark  = Color(hex: 0x173E22)   // ForestDark
    static let mint        = Color(hex: 0xE5F7E9)   // Mint
    static let page        = Color(hex: 0xF8FBF9)   // Page
    static let pageCool    = Color(hex: 0xF7F8FF)   // fondo de Mi Ganado, Ajustes, Historial
    static let ink         = Color(hex: 0x26332B)   // Ink
    static let inkSoft     = Color(hex: 0x505B52)   // texto secundario de las tarjetas
    static let muted       = Color(hex: 0x738077)   // Muted
    static let outlineSoft = Color(hex: 0xDDE6DF)   // OutlineSoft
    static let hairline    = Color(hex: 0xD7DED7)   // líneas de Mi Ganado
    static let cameraRing  = Color(hex: 0x8DF4B7)   // anillo del botón de cámara
    static let navInk      = Color(hex: 0x41493E)   // íconos de la barra inferior
    static let paleBlue    = Color(hex: 0xEEF3FF)   // datos de la ficha
    static let iconGreen   = Color(hex: 0xE9F4EC)
    static let logoutRed   = Color(hex: 0xAD3939)
    static let errorRed    = Color(hex: 0xB33F3F)

    static let green500  = forest
    static let green400  = Color(hex: 0x007153)
    static let green300  = Color(hex: 0x91E8BE)
    static let green200  = Color(hex: 0x9CE8C4)
    static let green100  = Color(hex: 0xA6ECCB)
    static let green50   = Color(hex: 0xE8FFF3)

    static let red500  = Color(hex: 0xBF2020)
    static let red400  = Color(hex: 0xB62626)
    static let red300  = Color(hex: 0xE8C2C2)
    static let red200  = Color(hex: 0xF4B5B5)
    static let red100  = Color(hex: 0xFFF0F0)

    static let yellow500  = Color(hex: 0xF1BC4D)
    static let yellow300  = Color(hex: 0xF1BC4D)
    static let yellow200  = Color(hex: 0xFFD588)
    static let yellow100  = Color(hex: 0xFFF5E6)

    static let orange300  = Color(hex: 0xB66528)
    static let orange200  = Color(hex: 0xFFD588)
    static let orange100  = Color(hex: 0xFFF5E6)

    static let green700  = forestDark
    static let emerald700 = Color(hex: 0x007153)
    static let emerald800 = Color(hex: 0x007153)
    static let mint300   = cameraRing

    static let red800    = Color(hex: 0xB62626)
    static let orange800 = Color(hex: 0xB84A1A)

    static let brown400  = Color(hex: 0xB84A1A)
    static let blue300   = Color(hex: 0xEAF0FA)
    static let blue100   = Color(hex: 0xE6EEFF)
    static let blue50    = Color(hex: 0xF1F5FB)
    static let navy900   = ink
    static let gray500   = inkSoft
    static let gray400   = muted
    static let gray300   = muted
    static let gray200   = hairline
    static let gray50    = page
    static let white     = Color(hex: 0xFFFFFF)
    static let black     = Color(hex: 0x000000)
}
