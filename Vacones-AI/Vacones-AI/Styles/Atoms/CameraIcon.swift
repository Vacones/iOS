//
//  CameraIcon.swift
//  Vacones-AI
//
//  Created by Ximena Perez Escalante on 22/11/26.
//

import SwiftUI

struct CameraIcon: View {
    private typealias CT = ColorTokens
    
    var color: Color = CT.actionPrimary
    var camSize: String
    
    var body: some View {
        Image(systemName: "camera.circle.fill")
            .foregroundStyle(color)
            .font(Font.system(size: (camSize == "sm") ? 56 : 70))
    }
}

#Preview {
    CameraIcon(camSize: "sm")
}
