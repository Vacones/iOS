//
//  StatusCircle.swift
//  Vacones-AI
//
//  Created by Ximena Perez Escalante on 22/11/26.
//

import SwiftUI

struct StatusCircle: View {
    private typealias CT = ColorTokens
    
    /// Nivel de `StatusLevel` (0 éxito, 1 advertencia, 2 atención, 3 error, 4 neutro).
    var color: Int = 0
    var size: CGFloat = 6
    
    var body: some View {
        Circle()
            .fill((StatusLevel(rawValue: color) ?? .success).solid)
            .frame(width: size, height: size)
    }
}

#Preview {
    StatusCircle(color:0)
}
