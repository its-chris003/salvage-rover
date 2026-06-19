# Build Log — Salvage Rover

Documenting the journey with the  messy parts included.

#Day 1 — Proving the brain (Phase 0)

Goal:Get the iPhone's LiDAR rendering a live depth map of the room.

Did:
- Set up Xcode: new SwiftUI project, signing with a free Apple Developer account, bundle ID.
- Added the camera usage permission (required or the app will crash on launch).
- Wrote a SwiftUI + ARKit view that reads the LiDAR scene depth map with each frame and colors it (near = red, far = blue) and it shows the straight ahead distance in meters.

Bugs I beat:
- Missing `import Combine` — `@Published` / `ObservableObject` wouldn't compile until added.
- "Developer Disk Image could not be mounted" — phone was locked and connecting over Wi-Fi.
  Fix: wired cable + unlock the phone + Auto-Lock off + enable Developer Mode.
- "Agree to the latest Program License Agreement" — I accepted it at developer.apple.com.
- Corrupted DerivedData then I cleared build data/indexes to fix a workspace write error.
- Provisioning profile didn't include the device — fixed by resyncing the Apple ID
  and letting Xcode auto-register the iPhone on Run.

Results:
- The depth map works. The room renders in color and updates live as I move.
- "Straight ahead" distance tracks correctly: it is small when pointed at a close object and 
  larger across the room.
- When tested outdoors  the LiDAR couldn't pick up cars (expected due to the 5m range + sunlight
  washes out the infrared). Confirmed it's an indoor, room scale sensor which serves 
  the indoor fetch robot use case.

Captured: a screen recording of the live depth map. 
