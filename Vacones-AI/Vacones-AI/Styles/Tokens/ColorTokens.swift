//
//  ColorTokens.swift
//  Vacones-AI
//
//  Created by Ximena Perez Escalante on 22/11/26.
//

import SwiftUI

enum ColorTokens {
    private typealias P = ColorPrimitives

    // MARK: - Backgrounds & surfaces
    static let background         = P.gray50     // app/screen background
    static let surface            = P.white      // cards, sheets, inputs
    static let surfaceBrand       = P.green50    // highlighted / selected cards
    static let surfaceInfo        = P.blue300    // info banners, neutral highlights

    // MARK: - Text & icons
    static let textPrimary        = P.black
    static let textSecondary      = P.gray500    // body text, labels
    static let textTertiary       = P.gray300    // placeholders, captions, disabled
    static let textBrand          = P.green500   // links, brand titles
    static let textOnAction       = P.white      // text on filled buttons

    // MARK: - Actions (buttons, toggles, links)
    static let actionPrimary      = P.green500   // filled primary button
    static let actionSecondary    = P.green400   // secondary / accent button
    static let actionSubtle       = P.green100   // tonal button background
    static let actionDestructive  = P.red400
    static let actionDisabled     = P.gray300

    // MARK: - Borders & dividers
    static let borderDefault      = P.gray300.opacity(0.3)
    static let borderStrong       = P.gray300
    static let borderBrand        = P.green300   // focused input, selected card
    static let borderError        = P.red300

    // MARK: - Feedback: success
    static let successBackground  = P.green50
    static let successBorder      = P.green200
    static let successForeground  = P.green500   // text/icon on successBackground
    static let successSolid       = P.green400   // badges, filled indicators

    // MARK: - Feedback: error
    static let errorBackground    = P.red100
    static let errorBorder        = P.red200
    static let errorForeground    = P.red400
    static let errorSolid         = P.red300
    static let errorStrong        = P.red500     // critical alerts, pressed destructive

    // MARK: - Feedback: warning
    static let warningBackground  = P.yellow100
    static let warningBorder      = P.yellow200
    static let warningForeground  = P.brown400   // readable text on yellow
    static let warningSolid       = P.yellow300

    // MARK: - Feedback: attention (between warning and error)
    static let attentionBackground = P.orange100
    static let attentionBorder     = P.orange200
    static let attentionSolid      = P.orange300
}
