//
//  StatusCircle.swift
//  Vacones-AI
//
//  Created by Ximena Perez Escalante on 22/11/26.
//

import SwiftUI

struct StatusCircle: View {
    private typealias CT = ColorTokens
    
    var color: Int = 0
    
    var body: some View {
        Image(systemName: "circle.fill")
            .font(Font.system(size: 6))
            .foregroundStyle(CT.successSolid)
    }
}

#Preview {
    StatusCircle(color:0)
}
