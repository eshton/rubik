import Foundation
import CubeKit

/// The rendering surface a `MovePlayer` drives. Kept platform-free (no SceneKit
/// types) so the player and its tests don't depend on Apple frameworks;
/// `CubeSceneController` provides the SceneKit implementation.
@MainActor
public protocol CubeAnimating: AnyObject {
    /// Set every sticker to match `state` immediately. The synchronization
    /// primitive — idempotent, and the truth after any animation.
    func repaint(from state: CubeState)

    /// Animate a single turn (face move or whole-cube rotation), then settle on
    /// `resultingState`.
    func animate(_ turn: Turn, resultingState: CubeState, duration: TimeInterval) async

    /// Emphasize `slots` (and optionally fade the rest) for teaching. A no-op
    /// visual hook used from Phase 4 onward.
    func setHighlight(slots: Set<CubeGeometry.Slot>, dimOthers: Bool)
}
