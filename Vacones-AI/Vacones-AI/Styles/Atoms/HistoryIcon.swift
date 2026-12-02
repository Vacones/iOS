//
//  HistoryIcon.swift
//  Vacones-AI
//
//  Created by Ximena Perez Escalante on 22/11/26.
//

import SwiftUI

struct HistoryIcon: View {
    private typealias CT = ColorTokens
    
    var color: Color = CT.actionPrimary
    
    var body: some View {
        Image(systemName: "clock.arrow.trianglehead.counterclockwise.rotate.90")
            .foregroundStyle(color)
    }
}

#Preview {
    HistoryIcon()
}
