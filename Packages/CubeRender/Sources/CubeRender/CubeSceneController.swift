#if canImport(SceneKit)
import Foundation
import SceneKit
import CubeKit

#if canImport(UIKit)
import UIKit
public typealias PlatformColor = UIColor
#elseif canImport(AppKit)
import AppKit
public typealias PlatformColor = NSColor
#endif

// SCNVector3 components are CGFloat on macOS but Float on iOS/tvOS; this bridges
// the two so geometry code can be written in plain Double.
#if os(macOS)
typealias SCNFloat = CGFloat
#else
typealias SCNFloat = Float
#endif

/// Builds and drives the SceneKit scene: 26 fixed cubie nodes whose stickers are
/// repainted from `CubeState.facelets`. Turns are animated cosmetically (rotate
/// the layer, then snap back and repaint), so there is no transform drift and
/// CubeKit remains the single source of truth. See the Phase 1 design notes.
@MainActor
public final class CubeSceneController: CubeAnimating {

    public let scene: SCNScene
    private let scheme: CubeColorScheme
    private var cubieNodes: [CubeGeometry.Slot: SCNNode] = [:]
    /// Facelet index → the specific material that paints it.
    private var stickerMaterials: [Int: SCNMaterial] = [:]
    private let spacing: Double = 1.0

    public init(scheme: CubeColorScheme = .western) {
        self.scene = SCNScene()
        self.scheme = scheme
        buildCubies()
        buildEnvironment()
    }

    // MARK: - Build

    private func plasticMaterial() -> SCNMaterial {
        let m = SCNMaterial()
        m.diffuse.contents = PlatformColor.black
        m.roughness.contents = 0.5
        return m
    }

    private func buildCubies() {
        for slot in CubeGeometry.slots {
            let box = SCNBox(width: 0.95, height: 0.95, length: 0.95, chamferRadius: 0.08)
            box.materials = (0..<6).map { _ in plasticMaterial() }
            let node = SCNNode(geometry: box)
            node.transform = homeTransform(slot)
            scene.rootNode.addChildNode(node)
            cubieNodes[slot] = node
        }
        // Bind each facelet to the exact material it colors.
        for i in 0..<54 {
            let slot = CubeGeometry.slot(forFacelet: i)
            let materialIndex = CubeGeometry.materialIndex(forNormal: CubeGeometry.normalFace(forFacelet: i))
            stickerMaterials[i] = cubieNodes[slot]?.geometry?.materials[materialIndex]
        }
    }

    private func buildEnvironment() {
        let camera = SCNNode()
        camera.camera = SCNCamera()
        camera.position = vector(4, 4, 6)
        camera.look(at: SCNVector3Zero)
        scene.rootNode.addChildNode(camera)

        let key = SCNNode()
        key.light = SCNLight()
        key.light!.type = .omni
        key.position = vector(6, 8, 8)
        scene.rootNode.addChildNode(key)

        let ambient = SCNNode()
        ambient.light = SCNLight()
        ambient.light!.type = .ambient
        ambient.light!.intensity = 350
        scene.rootNode.addChildNode(ambient)
    }

    private func homeTransform(_ slot: CubeGeometry.Slot) -> SCNMatrix4 {
        SCNMatrix4MakeTranslation(
            SCNFloat(Double(slot.x) * spacing),
            SCNFloat(Double(slot.y) * spacing),
            SCNFloat(Double(slot.z) * spacing)
        )
    }

    // MARK: - CubeAnimating

    public func repaint(from state: CubeState) {
        let facelets = state.facelets
        for i in 0..<54 {
            stickerMaterials[i]?.diffuse.contents = scheme.color(for: facelets[i]).platformColor
        }
    }

    public func animate(_ move: Move, resultingState: CubeState, duration: TimeInterval) async {
        let layer = CubeGeometry.slots(in: move.face)

        // Reparent the layer under a pivot at the origin so a single rotation
        // spins all nine cubies about the face axis.
        let pivot = SCNNode()
        scene.rootNode.addChildNode(pivot)
        for slot in layer {
            if let node = cubieNodes[slot] {
                node.removeFromParentNode()
                pivot.addChildNode(node)
            }
        }

        let quarter = Double.pi / 2
        let angle: Double
        switch move.direction {
        case .clockwise: angle = -quarter          // CW seen from outside = −90° about +normal
        case .counterClockwise: angle = quarter
        case .double: angle = -2 * quarter
        }

        await withCheckedContinuation { (continuation: CheckedContinuation<Void, Never>) in
            pivot.runAction(.rotate(by: CGFloat(angle), around: axisVector(for: move.face), duration: duration)) {
                continuation.resume()
            }
        }

        // Snap the cubies back to their home slots and let the repaint reflect
        // the move — visually seamless because colors now match the rotation.
        for slot in layer {
            if let node = cubieNodes[slot] {
                node.removeFromParentNode()
                node.transform = homeTransform(slot)
                scene.rootNode.addChildNode(node)
            }
        }
        pivot.removeFromParentNode()
        repaint(from: resultingState)
    }

    public func setHighlight(slots: Set<CubeGeometry.Slot>, dimOthers: Bool) {
        for (slot, node) in cubieNodes {
            node.opacity = (dimOthers && !slots.contains(slot)) ? 0.2 : 1.0
        }
    }

    // MARK: - Vector helpers

    private func axisVector(for face: Face) -> SCNVector3 {
        switch face {
        case .U: return vector(0, 1, 0)
        case .D: return vector(0, -1, 0)
        case .R: return vector(1, 0, 0)
        case .L: return vector(-1, 0, 0)
        case .F: return vector(0, 0, 1)
        case .B: return vector(0, 0, -1)
        }
    }

    private func vector(_ x: Double, _ y: Double, _ z: Double) -> SCNVector3 {
        SCNVector3(x: SCNFloat(x), y: SCNFloat(y), z: SCNFloat(z))
    }
}

extension RGBColor {
    /// Bridge to the platform color type for SceneKit materials.
    var platformColor: PlatformColor {
        PlatformColor(red: CGFloat(red), green: CGFloat(green), blue: CGFloat(blue), alpha: 1)
    }
}
#endif
