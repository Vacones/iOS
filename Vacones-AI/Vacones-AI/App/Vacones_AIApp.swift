//
//  Vacones_AIApp.swift
//  Vacones-AI
//
//  Created by Ximena Perez Escalante on 22/11/26.
//

import SwiftUI

@main
struct Vacones_AIApp: App {
    /// La animación del logo se ve cada vez que se abre la app.
    @State private var isShowingSplash = true

    var body: some Scene {
        WindowGroup {
            ZStack {
                ContentView()
                if isShowingSplash {
                    SplashVideoView {
                        withAnimation(.easeOut(duration: 0.35)) { isShowingSplash = false }
                    }
                    .transition(.opacity)
                    .zIndex(1)
                }
            }
        }
    }
}
