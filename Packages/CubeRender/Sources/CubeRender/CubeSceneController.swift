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

// SCNVector3 / matrix components are CGFloat on macOS but Float on iOS/tvOS;
// this bridges the two so geometry code can be written in plain Double.
#if os(macOS)
typealias SCNFloat = CGFloat
#else
typealias SCNFloat = Float
#endif

/// Builds and drives the SceneKit scene. All cubies live under a **container**
/// node that carries the cube's current orientation, so:
/// - a **face turn** spins the *body* layer under the container (repaint from
///   `CubeState.facelets` afterward — fixed-slot, drift-free), and
/// - a **rotation** spins the whole container, leaving the stickers untouched.
///
/// The camera and lights hang off the root (not the container), so the cube
/// turns in front of a fixed camera.
@MainActor
public final class CubeSceneController: CubeAnimating {

    public let scene: SCNScene
    private let cubeContainer = SCNNode()
    private let scheme: CubeColorScheme
    private var cubieNodes: [CubeGeometry.Slot: SCNNode] = [:]
    /// Facelet index → the specific material that paints it.
    private var stickerMaterials: [Int: SCNMaterial] = [:]
    private let spacing: Double = 1.0

    public init(scheme: CubeColorScheme = .western) {
        self.scene = SCNScene()
        self.scheme = scheme
        scene.rootNode.addChildNode(cubeContainer)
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
            cubeContainer.addChildNode(node)
            cubieNodes[slot] = node
        }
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

    public func animate(_ turn: Turn, resultingState: CubeState, duration: TimeInterval) async {
        switch turn {
        case .face(let move):
            // The logical face resolves (through the grip) to the body face
            // whose layer physically moves.
            let bodyFace = resultingState.orientation.bodyFace(forSpace: move.face)
            await animateLayer(bodyFace: bodyFace, direction: move.direction, duration: duration)
            repaint(from: resultingState)
        case .rotation(let rotation):
            await animateWholeCube(rotation, duration: duration)
            repaint(from: resultingState)   // pieces unchanged; keeps state authoritative
        }
    }

    private func animateLayer(bodyFace: Face, direction: Move.Direction, duration: TimeInterval) async {
        let layer = CubeGeometry.slots(in: bodyFace)
        let pivot = SCNNode()
        cubeContainer.addChildNode(pivot)
        for slot in layer {
            if let node = cubieNodes[slot] {
                node.removeFromParentNode()
                pivot.addChildNode(node)
            }
        }
        await withCheckedContinuation { (continuation: CheckedContinuation<Void, Never>) in
            pivot.runAction(.rotate(by: CGFloat(signedAngle(direction)),
                                    around: axisVector(for: bodyFace),
                                    duration: duration)) {
                continuation.resume()
            }
        }
        for slot in layer {
            if let node = cubieNodes[slot] {
                node.removeFromParentNode()
                node.transform = homeTransform(slot)
                cubeContainer.addChildNode(node)
            }
        }
        pivot.removeFromParentNode()
    }

    private func animateWholeCube(_ rotation: Rotation, duration: TimeInterval) async {
        let axis = spaceAxis(for: rotation.axis)
        let angle = signedAngle(rotation.direction)
        // Compose the rotation in world space onto the container's current grip.
        let delta = SCNMatrix4MakeRotation(SCNFloat(angle), axis.x, axis.y, axis.z)
        let target = SCNMatrix4Mult(delta, cubeContainer.transform)
        await withCheckedContinuation { (continuation: CheckedContinuation<Void, Never>) in
            SCNTransaction.begin()
            SCNTransaction.animationDuration = duration
            SCNTransaction.completionBlock = { continuation.resume() }
            cubeContainer.transform = target
            SCNTransaction.commit()
        }
        cubeContainer.transform = target   // pin exactly to avoid drift
    }

    public func setHighlight(slots: Set<CubeGeometry.Slot>, dimOthers: Bool) {
        for (slot, node) in cubieNodes {
            node.opacity = (dimOthers && !slots.contains(slot)) ? 0.2 : 1.0
        }
    }

    // MARK: - Vector / angle helpers

    /// Clockwise-from-outside is −90° about the outward normal (matching
    /// CubeKit's turn directions).
    private func signedAngle(_ direction: Move.Direction) -> Double {
        let quarter = Double.pi / 2
        switch direction {
        case .clockwise: return -quarter
        case .counterClockwise: return quarter
        case .double: return -2 * quarter
        }
    }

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

    /// The world axis a whole-cube rotation spins about (x↔R, y↔U, z↔F).
    private func spaceAxis(for axis: Rotation.Axis) -> (x: SCNFloat, y: SCNFloat, z: SCNFloat) {
        switch axis {
        case .x: return (1, 0, 0)
        case .y: return (0, 1, 0)
        case .z: return (0, 0, 1)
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
