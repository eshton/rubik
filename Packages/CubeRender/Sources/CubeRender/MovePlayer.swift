#if canImport(Combine)
import Foundation
import Combine
import CubeKit

/// Drives playback on a `CubeAnimating` surface: a turn queue with play/pause,
/// single-stepping in both directions, and adjustable speed. Holds the
/// authoritative `CubeState` by applying each `Turn` through CubeKit, so the
/// renderer only ever mirrors a state the model vouches for.
@MainActor
public final class MovePlayer: ObservableObject {

    /// Number of turns applied so far (0 = initial state, `turns.count` = end).
    @Published public private(set) var index: Int = 0
    @Published public private(set) var isPlaying: Bool = false

    public let turns: [Turn]
    public let initialState: CubeState
    public private(set) var state: CubeState

    /// Seconds per turn animation.
    public var stepDuration: TimeInterval = 0.3

    private weak var controller: CubeAnimating?

    public init(initialState: CubeState = .solved, turns: [Turn]) {
        self.initialState = initialState
        self.state = initialState
        self.turns = turns
    }

    /// Convenience for a face-only sequence.
    public convenience init(initialState: CubeState = .solved, moves: [Move]) {
        self.init(initialState: initialState, turns: moves.map(Turn.face))
    }

    /// Connect a rendering surface and paint the current state onto it.
    public func attach(_ controller: CubeAnimating) {
        self.controller = controller
        controller.repaint(from: state)
    }

    public var isAtEnd: Bool { index >= turns.count }
    public var isAtStart: Bool { index == 0 }

    /// Play the next queued turn.
    public func stepForward() async {
        guard index < turns.count else { return }
        let turn = turns[index]
        let next = state.applying(turn)
        await controller?.animate(turn, resultingState: next, duration: stepDuration)
        state = next
        index += 1
    }

    /// Undo the most recently played turn.
    public func stepBackward() async {
        guard index > 0 else { return }
        index -= 1
        let inverse = turns[index].inverse
        let previous = state.applying(inverse)
        await controller?.animate(inverse, resultingState: previous, duration: stepDuration)
        state = previous
    }

    /// Play through the remaining turns. Stops at the end or when `pause()` is
    /// called.
    public func play() {
        guard !isPlaying else { return }
        isPlaying = true
        Task { @MainActor in
            while isPlaying && index < turns.count {
                await stepForward()
            }
            isPlaying = false
        }
    }

    public func pause() {
        isPlaying = false
    }

    /// Jump back to the start (no animation).
    public func reset() {
        isPlaying = false
        index = 0
        state = initialState
        controller?.repaint(from: state)
    }
}
#endif
