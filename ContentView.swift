import SwiftUI
import ARKit
import Combine   // needed for @Published / ObservableObject

// THE ENGINE: talks to the LiDAR and turns depth into a picture
final class DepthViewModel: NSObject, ObservableObject, ARSessionDelegate {

    // ARKit's core object — runs the camera + LiDAR + motion tracking together.
    let session = ARSession()

    // @Published = "when this changes, update the screen automatically."
    @Published var depthImage: UIImage?     // the color depth picture we draw
    @Published var centerMeters: Float = 0  // distance straight ahead, in meters

    // Used to throttle how often we process frames (see below).
    private var lastProcess: TimeInterval = 0

    override init() {
        super.init()
        session.delegate = self  // "send camera frames to THIS object"
    }

    // Called once when the view appears — starts the LiDAR session.
    func start() {
        // Safety check: does this phone actually have LiDAR depth? (Pro models only)
        guard ARWorldTrackingConfiguration.supportsFrameSemantics(.sceneDepth) else {
            print("Scene depth (LiDAR) not supported on this device.")
            return
        }
        let config = ARWorldTrackingConfiguration()
        config.frameSemantics = .sceneDepth   // THE key line: "give me LiDAR depth each frame"
        session.run(config)                   // go
    }

    // ARKit calls this automatically for EVERY camera frame (~60 times/second).
    func session(_ session: ARSession, didUpdate frame: ARFrame) {

        // Throttle to ~15 fps. Processing all 60 would overheat/lag the phone.
        guard frame.timestamp - lastProcess > 1.0 / 15.0 else { return }
        lastProcess = frame.timestamp

        // Grab the LiDAR depth map for this frame (bail if it's not ready).
        guard let depth = frame.sceneDepth?.depthMap else { return }

        // Turn the raw depth into a picture + a center distance.
        let (image, center) = process(depth)

        // UI updates MUST happen on the main thread, so hop back to it.
        DispatchQueue.main.async {
            self.depthImage = image
            self.centerMeters = center
        }
    }

    // Takes raw depth data -> returns (color image, distance straight ahead)
    private func process(_ depth: CVPixelBuffer) -> (UIImage?, Float) {

        // The depth map is raw memory. Lock it before reading, unlock when done.
        CVPixelBufferLockBaseAddress(depth, .readOnly)
        defer { CVPixelBufferUnlockBaseAddress(depth, .readOnly) }  // runs automatically on exit

        let width  = CVPixelBufferGetWidth(depth)
        let height = CVPixelBufferGetHeight(depth)
        guard let base = CVPixelBufferGetBaseAddress(depth) else { return (nil, 0) }

        // "stride" = floats per row (rows can be padded, so use this, not width, to index).
        let stride = CVPixelBufferGetBytesPerRow(depth) / MemoryLayout<Float32>.size
        let floats = base.assumingMemoryBound(to: Float32.self)  // view the data as distances (meters)

        // The CENTER pixel = the distance straight ahead. THIS is your readout number.
        let center = floats[(height / 2) * stride + (width / 2)]

        // Build a color image: near = red, middle = green, far = blue. Cap at 4 meters.
        let maxMeters: Float = 4.0
        var rgba = [UInt8](repeating: 255, count: width * height * 4)  // 4 bytes per pixel (R,G,B,A)

        for y in 0..<height {
            for x in 0..<width {
                let d = floats[y * stride + x]   // distance at this pixel
                let p = (y * width + x) * 4      // where this pixel sits in the rgba array

                // No reading here? Paint it black and move on.
                if d.isNaN || d <= 0 { rgba[p] = 0; rgba[p+1] = 0; rgba[p+2] = 0; continue }

                let t = min(max(d / maxMeters, 0), 1)          // normalize distance to 0...1
                rgba[p]   = UInt8(max(0, 1 - 2 * t) * 255)     // RED   strongest when near
                rgba[p+1] = UInt8((1 - abs(2 * t - 1)) * 255)  // GREEN strongest in the middle
                rgba[p+2] = UInt8(max(0, 2 * t - 1) * 255)     // BLUE  strongest when far
            }
        }

        // Wrap that pixel array into an actual image the screen can show.
        let cs = CGColorSpaceCreateDeviceRGB()
        let info = CGImageAlphaInfo.premultipliedLast.rawValue
        var pixels = rgba
        guard let ctx = CGContext(data: &pixels, width: width, height: height,
                                  bitsPerComponent: 8, bytesPerRow: width * 4,
                                  space: cs, bitmapInfo: info),
              let cg = ctx.makeImage() else { return (nil, center.isNaN ? 0 : center) }

        return (UIImage(cgImage: cg), center.isNaN ? 0 : center)
    }
}

// ============================================================
// THE SCREEN: shows the depth picture + the distance readout
// ============================================================
struct ContentView: View {

    // Creates and holds our engine; redraws when its @Published values change.
    @StateObject private var vm = DepthViewModel()

    var body: some View {
        ZStack {  // layers stacked back-to-front
            Color.black.ignoresSafeArea()  // black background

            // If we have a depth image, show it. Otherwise show a hint.
            if let img = vm.depthImage {
                Image(uiImage: img)
                    .resizable()
                    .aspectRatio(contentMode: .fit)
                    .rotationEffect(.degrees(90))  // if it looks sideways, try -90 or 0
            } else {
                Text("Move the phone around your room…")
                    .foregroundColor(.white)
            }

            // The "Straight ahead: X.XX m" readout, pinned near the bottom.
            VStack {
                Spacer()
                Text(String(format: "Straight ahead: %.2f m", vm.centerMeters))
                    .font(.headline)
                    .foregroundColor(.white)
                    .padding(12)
                    .background(Color.black.opacity(0.5))
                    .cornerRadius(10)
                    .padding(.bottom, 50)
            }
        }
        .onAppear { vm.start() }  // start the LiDAR when the screen appears
    }
}
