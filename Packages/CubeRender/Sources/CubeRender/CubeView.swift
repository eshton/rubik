#if canImport(SwiftUI) && canImport(SceneKit)
import SwiftUI
import SceneKit
import CubeKit

/// A SwiftUI view that renders a `CubeState` in 3D and (optionally) plays a
/// `MovePlayer`'s move queue. Drag to orbit the camera.
///
/// - `CubeView(state:)` renders a static state and repaints on change.
/// - `CubeView(player:)` binds a `MovePlayer`, which drives the animations.
public struct CubeView {
    private let state: CubeState
    private let player: MovePlayer?
    private let scheme: CubeColorScheme

    public init(state: CubeState, scheme: CubeColorScheme = .western) {
        self.state = state
        self.player = nil
        self.scheme = scheme
    }

    public init(player: MovePlayer, scheme: CubeColorScheme = .western) {
        self.player = player
        self.state = .solved   // unused while a player drives; player owns the state
        self.scheme = scheme
    }

    /// Retains the controller across SwiftUI view updates.
    @MainActor public final class Coordinator {
        var controller: CubeSceneController?
    }

    @MainActor func makeSceneView(_ coordinator: Coordinator) -> SCNView {
        let view = SCNView()
        let controller = CubeSceneController(scheme: scheme)
        coordinator.controller = controller
        view.scene = controller.scene
        view.allowsCameraControl = true
        view.autoenablesDefaultLighting = false
        view.backgroundColor = .clear
        view.antialiasingMode = .multisampling4X

        if let player {
            player.attach(controller)
        } else {
            controller.repaint(from: state)
        }
        return view
    }

    @MainActor func updateSceneView(_ coordinator: Coordinator) {
        // When a player is driving, it repaints via animations; otherwise mirror
        // the latest static state.
        if player == nil {
            coordinator.controller?.repaint(from: state)
        }
    }
}

#if canImport(UIKit)
extension CubeView: UIViewRepresentable {
    public func makeCoordinator() -> Coordinator { Coordinator() }
    public func makeUIView(context: Context) -> SCNView { makeSceneView(context.coordinator) }
    public func updateUIView(_ uiView: SCNView, context: Context) { updateSceneView(context.coordinator) }
}
#elseif canImport(AppKit)
extension CubeView: NSViewRepresentable {
    public func makeCoordinator() -> Coordinator { Coordinator() }
    public func makeNSView(context: Context) -> SCNView { makeSceneView(context.coordinator) }
    public func updateNSView(_ nsView: SCNView, context: Context) { updateSceneView(context.coordinator) }
}
#endif

// MARK: - Previews

#if DEBUG
#Preview("Solved") {
    CubeView(state: .solved)
        .frame(width: 320, height: 320)
}

#Preview("Scramble") {
    CubeView(state: CubeState.scramble(length: 20).state)
        .frame(width: 320, height: 320)
}
#endif
#endif
