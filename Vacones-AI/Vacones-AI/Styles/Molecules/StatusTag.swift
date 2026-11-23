//
//  StatusTag.swift
//  Vacones-AI
//
//  Created by Ximena Perez Escalante on 22/11/26.
//

import SwiftUI

struct StatusTag: View {
    private typealias CT = ColorTokens
    
    var text: String
    var status: Int = 0
    
    var body: some View {
        HStack {
            StatusCircle()
            Text(text)
        }
        .font(.system(size: 10, weight: .bold))
        .foregroundStyle(CT.textBrand)
        .padding(.horizontal, 10)
        .padding(.vertical, 6)
        .background(CT.successBackground, in: Capsule())
        .overlay(Capsule().stroke(CT.actionSecondary, lineWidth: 1.5))
    }
}

#Preview {
    StatusTag(text: "Óptimo")
}
