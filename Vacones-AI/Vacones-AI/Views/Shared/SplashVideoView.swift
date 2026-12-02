//
//  SplashVideoView.swift
//  Vacones-AI
//
//  Created by Ximena Perez Escalante on 01/12/26.
//

import AVFoundation
import SwiftUI

/// Animación del logo (`LogoVaconesAIAnimation.mp4`) que se reproduce al abrir la app.
/// El video tiene fondo blanco, así que la pantalla también es blanca.
struct SplashVideoView: View {
    var onFinish: () -> Void

    var body: some View {
        ZStack {
            Color.white.ignoresSafeArea()
            if let url = Bundle.main.url(forResource: "LogoVaconesAIAnimation", withExtension: "mp4") {
                SplashPlayer(url: url, onFinish: onFinish)
                    .aspectRatio(1, contentMode: .fit)
                    .frame(maxWidth: 420)
                    .accessibilityLabel("Vacones AI")
            }
        }
        .task {
            // Si no está el video, o no avisa que terminó, no se queda atorada la app.
            guard Bundle.main.url(forResource: "LogoVaconesAIAnimation", withExtension: "mp4") != nil else {
                onFinish()
                return
            }
            try? await Task.sleep(for: .seconds(5))
            onFinish()
        }
    }
}

private struct SplashPlayer: UIViewRepresentable {
    let url: URL
    var onFinish: () -> Void

    func makeUIView(context: Context) -> PlayerView {
        let view = PlayerView()
        let player = AVPlayer(url: url)
        player.isMuted = true
        view.playerLayer.player = player
        view.playerLayer.videoGravity = .resizeAspect
        view.backgroundColor = .white
        context.coordinator.observe(player)
        player.play()
        return view
    }

    func updateUIView(_ uiView: PlayerView, context: Context) {}

    func makeCoordinator() -> Coordinator { Coordinator(onFinish: onFinish) }

    final class Coordinator {
        let onFinish: () -> Void
        private var token: NSObjectProtocol?

        init(onFinish: @escaping () -> Void) { self.onFinish = onFinish }

        func observe(_ player: AVPlayer) {
            token = NotificationCenter.default.addObserver(forName: .AVPlayerItemDidPlayToEndTime,
                                                           object: player.currentItem, queue: .main) { [weak self] _ in
                self?.onFinish()
            }
        }

        deinit { token.map(NotificationCenter.default.removeObserver) }
    }

    final class PlayerView: UIView {
        override class var layerClass: AnyClass { AVPlayerLayer.self }
        var playerLayer: AVPlayerLayer { layer as! AVPlayerLayer }
    }
}
