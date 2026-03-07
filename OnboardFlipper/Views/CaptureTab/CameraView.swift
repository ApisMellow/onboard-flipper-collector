import SwiftUI
import AVFoundation

class PreviewUIView: UIView {
    private var previewLayer: AVCaptureVideoPreviewLayer?

    func setSession(_ session: AVCaptureSession) {
        let layer = AVCaptureVideoPreviewLayer(session: session)
        layer.videoGravity = .resizeAspectFill
        layer.frame = bounds
        self.layer.addSublayer(layer)
        previewLayer = layer
    }

    override func layoutSubviews() {
        super.layoutSubviews()
        previewLayer?.frame = bounds
    }
}

struct CameraPreviewView: UIViewRepresentable {
    let session: AVCaptureSession

    func makeUIView(context: Context) -> PreviewUIView {
        let view = PreviewUIView()
        view.setSession(session)
        return view
    }

    func updateUIView(_ uiView: PreviewUIView, context: Context) {}
}

struct CameraView: View {
    @State private var camera = CameraManager()
    var onPhotoCaptured: (UIImage) -> Void

    var body: some View {
        ZStack {
            CameraPreviewView(session: camera.session)
                .ignoresSafeArea()

            if !camera.isAuthorized {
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
                HStack {
                    Button {
                        camera.useSlowShutter.toggle()
                    } label: {
                        Image(systemName: camera.useSlowShutter ? "light.min" : "sun.max")
                            .font(.title2)
                            .foregroundStyle(.white)
                            .padding(12)
                            .background(.ultraThinMaterial, in: Circle())
                    }
                    .padding(.leading, 16)
                    .padding(.top, 8)
                    Spacer()
                }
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
