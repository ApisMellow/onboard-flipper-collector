import AVFoundation
import os
import UIKit
import Observation

@Observable
final class CameraManager: NSObject {
    var capturedImage: UIImage?
    var isAuthorized = false
    var error: String?

    let session = AVCaptureSession()
    private let output = AVCapturePhotoOutput()
    private var device: AVCaptureDevice?
    private var continuation: CheckedContinuation<UIImage, Error>?

    func requestAccess() async {
        let status = AVCaptureDevice.authorizationStatus(for: .video)
        switch status {
        case .authorized:
            isAuthorized = true
        case .notDetermined:
            isAuthorized = await AVCaptureDevice.requestAccess(for: .video)
        default:
            isAuthorized = false
        }
    }

    func startSession() {
        guard isAuthorized else { return }

        session.beginConfiguration()
        session.sessionPreset = .photo

        guard let camera = AVCaptureDevice.default(.builtInWideAngleCamera, for: .video, position: .back),
              let input = try? AVCaptureDeviceInput(device: camera) else {
            error = "Camera not available"
            AppLogger.camera.error("startSession: camera device not available")
            return
        }

        if session.canAddInput(input) { session.addInput(input) }
        if session.canAddOutput(output) { session.addOutput(output) }

        session.commitConfiguration()

        device = camera
        configureExposure(device: camera)

        DispatchQueue.global(qos: .userInitiated).async { [weak self] in
            self?.session.startRunning()
        }
    }

    private func configureExposure(device: AVCaptureDevice) {
        guard device.isExposureModeSupported(.custom) else { return }

        do {
            try device.lockForConfiguration()

            let desiredDuration = CMTime(value: 1, timescale: 30)
            let clampedDuration = max(device.activeFormat.minExposureDuration,
                                      min(desiredDuration, device.activeFormat.maxExposureDuration))

            let iso = sqrt(device.activeFormat.minISO * device.activeFormat.maxISO)

            device.setExposureModeCustom(duration: clampedDuration, iso: iso, completionHandler: nil)
            device.unlockForConfiguration()
        } catch {
            self.error = "Could not configure exposure: \(error.localizedDescription)"
            AppLogger.camera.error("configureExposure: \(error.localizedDescription)")
        }
    }

    func stopSession() {
        session.stopRunning()
    }

    func capturePhoto() async throws -> UIImage {
        try await withCheckedThrowingContinuation { continuation in
            self.continuation = continuation
            let settings = AVCapturePhotoSettings()
            output.capturePhoto(with: settings, delegate: self)
        }
    }
}

extension CameraManager: AVCapturePhotoCaptureDelegate {
    func photoOutput(_ output: AVCapturePhotoOutput, didFinishProcessingPhoto photo: AVCapturePhoto, error: Error?) {
        if let error {
            continuation?.resume(throwing: error)
            continuation = nil
            return
        }

        guard let data = photo.fileDataRepresentation(),
              let image = UIImage(data: data) else {
            continuation?.resume(throwing: ClassifierService.ClassifierError.invalidImage)
            continuation = nil
            return
        }

        capturedImage = image
        continuation?.resume(returning: image)
        continuation = nil
    }
}
