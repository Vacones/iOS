//
//  LiveCamera.swift
//  Vacones-AI
//
//  Created by Ximena Perez Escalante on 01/12/26.
//

import AVFoundation
import SwiftUI
import UIKit

/// Cámara en vivo dentro de la tarjeta de Analizar, sin abrir otra pantalla
@Observable
final class LiveCameraController: NSObject, AVCapturePhotoCaptureDelegate {
    enum Permission { case unknown, granted, denied }

    let session = AVCaptureSession()
    private(set) var permission: Permission = .unknown
    private(set) var isFront = false
    private(set) var isTakingPhoto = false
    private(set) var isAvailable = true

    private let output = AVCapturePhotoOutput()
    private let queue = DispatchQueue(label: "vacones.camera")
    private var onPhoto: ((UIImage?) -> Void)?
    private var configured = false

    override init() {
        super.init()
        switch AVCaptureDevice.authorizationStatus(for: .video) {
        case .authorized: permission = .granted
        case .notDetermined: permission = .unknown
        default: permission = .denied
        }
    }

    func requestPermission() async {
        let granted = await AVCaptureDevice.requestAccess(for: .video)
        permission = granted ? .granted : .denied
        if granted { start() }
    }

    func start() {
        guard permission == .granted else { return }
        let front = isFront
        queue.async { [weak self] in
            guard let self else { return }
            if !self.configured || self.currentPosition != (front ? .front : .back) {
                self.configure(front: front)
            }
            if !self.session.isRunning { self.session.startRunning() }
        }
    }

    func stop() {
        queue.async { [weak self] in
            if self?.session.isRunning == true { self?.session.stopRunning() }
        }
    }

    func switchLens() {
        isFront.toggle()
        start()
    }

    func capture(_ completion: @escaping (UIImage?) -> Void) {
        guard !isTakingPhoto, isAvailable else { completion(nil); return }
        isTakingPhoto = true
        onPhoto = completion
        queue.async { [weak self] in
            guard let self else { return }
            let settings = AVCapturePhotoSettings(format: [AVVideoCodecKey: AVVideoCodecType.jpeg])
            self.output.capturePhoto(with: settings, delegate: self)
        }
    }

    private var currentPosition: AVCaptureDevice.Position? {
        (session.inputs.first as? AVCaptureDeviceInput)?.device.position
    }

    private func configure(front: Bool) {
        session.beginConfiguration()
        session.sessionPreset = .photo
        session.inputs.forEach(session.removeInput)
        let device = AVCaptureDevice.default(.builtInWideAngleCamera, for: .video, position: front ? .front : .back)
        guard let device, let input = try? AVCaptureDeviceInput(device: device), session.canAddInput(input) else {
            session.commitConfiguration()
            DispatchQueue.main.async { self.isAvailable = false }
            return
        }
        session.addInput(input)
        if !session.outputs.contains(output), session.canAddOutput(output) {
            session.addOutput(output)
        }
        session.commitConfiguration()
        configured = true
        DispatchQueue.main.async { self.isAvailable = true }
    }

    func photoOutput(_ output: AVCapturePhotoOutput, didFinishProcessingPhoto photo: AVCapturePhoto, error: Error?) {
        let image = photo.fileDataRepresentation().flatMap(UIImage.init(data:))
        DispatchQueue.main.async {
            self.isTakingPhoto = false
            self.onPhoto?(error == nil ? image : nil)
            self.onPhoto = nil
        }
    }
}

/// Vista previa de la cámara que llena su contenedor.
struct LiveCameraPreview: UIViewRepresentable {
    let session: AVCaptureSession

    func makeUIView(context: Context) -> PreviewView {
        let view = PreviewView()
        view.previewLayer.session = session
        view.previewLayer.videoGravity = .resizeAspectFill
        return view
    }

    func updateUIView(_ uiView: PreviewView, context: Context) {}

    final class PreviewView: UIView {
        override class var layerClass: AnyClass { AVCaptureVideoPreviewLayer.self }
        var previewLayer: AVCaptureVideoPreviewLayer { layer as! AVCaptureVideoPreviewLayer }
    }
}
