//
//  Typography.swift
//  Vacones-AI
//
//  Created by Ximena Perez Escalante on 23/11/26.
//

import SwiftUI

/// Escala tipográfica del diseño (Plus Jakarta Sans para títulos e Inter para texto).
/// Se usa la fuente del sistema con los mismos tamaños y pesos.
enum Typography {
    static let display      = Font.system(size: 36, weight: .heavy)
    static let title1       = Font.system(size: 24, weight: .heavy)
    static let title2       = Font.system(size: 18, weight: .bold)
    static let title3       = Font.system(size: 16, weight: .bold)
    static let metric       = Font.system(size: 28, weight: .heavy)
    static let metricSmall  = Font.system(size: 22, weight: .heavy)

    static let bodyStrong   = Font.system(size: 14, weight: .bold)
    static let body         = Font.system(size: 14, weight: .regular)
    static let bodySmall    = Font.system(size: 13, weight: .regular)
    static let label        = Font.system(size: 12, weight: .semibold)
    static let labelBold    = Font.system(size: 12, weight: .bold)
    static let caption      = Font.system(size: 11, weight: .bold)
    static let captionRegular = Font.system(size: 11, weight: .regular)
    static let micro        = Font.system(size: 10, weight: .bold)
    static let mono         = Font.system(size: 11, weight: .bold, design: .monospaced)
}
