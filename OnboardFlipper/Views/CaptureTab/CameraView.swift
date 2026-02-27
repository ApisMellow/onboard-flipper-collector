import SwiftUI
import AVFoundation

struct CameraView: View {
    @State private var camera = CameraManager()
    @State private var currentFrame: CGImage?
    var onPhotoCaptured: (UIImage) -> Void

    var body: some View {
        ZStack {
            if let frame = currentFrame {
                Image(decorative: frame, scale: 1.0)
                    .resizable()
                    .scaledToFill()
                    .ignoresSafeArea()
            } else {
                Color.black
                    .ignoresSafeArea()
                    .overlay {
                        if !camera.isAuthorized {
                            Text("Camera access required")
                                .foregroundStyle(.white)
                        } else {
                            ProgressView()
                                .tint(.white)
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
            for await frame in camera.previewStream {
                currentFrame = frame
            }
        }
        .onDisappear {
            camera.stopSession()
        }
    }
}
