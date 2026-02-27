import SwiftUI
import AVFoundation

struct CameraPreviewView: UIViewRepresentable {
    let session: AVCaptureSession

    func makeUIView(context: Context) -> UIView {
        let view = UIView()
        let previewLayer = AVCaptureVideoPreviewLayer(session: session)
        previewLayer.videoGravity = .resizeAspectFill
        view.layer.addSublayer(previewLayer)
        context.coordinator.previewLayer = previewLayer
        return view
    }

    func updateUIView(_ uiView: UIView, context: Context) {
        context.coordinator.previewLayer?.frame = uiView.bounds
    }

    func makeCoordinator() -> Coordinator { Coordinator() }

    class Coordinator {
        var previewLayer: AVCaptureVideoPreviewLayer?
    }
}

struct CameraView: View {
    @State private var camera = CameraManager()
    var onPhotoCaptured: (UIImage) -> Void

    var body: some View {
        ZStack {
            if camera.isAuthorized {
                CameraPreviewView(session: camera.session)
                    .ignoresSafeArea()
            } else {
                Color.black
                    .ignoresSafeArea()
                    .overlay {
                        VStack(spacing: 12) {
                            Image(systemName: "camera.fill")
                                .font(.largeTitle)
                                .foregroundStyle(.white.opacity(0.6))
                            Text("Camera access required")
                                .foregroundStyle(.white)
                        }
                    }
            }

            VStack {
                Spacer()
                Button {
                    Task {
                        if let image = try? await camera.capturePhoto() {
                            onPhotoCaptured(image)
                        }
                    }
                } label: {
                    Circle()
                        .fill(.white)
                        .frame(width: 72, height: 72)
                        .overlay {
                            Circle()
                                .stroke(.white.opacity(0.5), lineWidth: 3)
                                .frame(width: 82, height: 82)
                        }
                }
                .padding(.bottom, 40)
            }
        }
        .task {
            await camera.requestAccess()
            camera.startSession()
        }
        .onDisappear {
            camera.stopSession()
        }
    }
}
