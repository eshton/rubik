#if canImport(Combine)
import Foundation
import Combine
import CubeKit

/// Drives move playback on a `CubeAnimating` surface: a move queue with
/// play/pause, single-stepping in both directions, and adjustable speed. Holds
/// the authoritative `CubeState` by applying each `Move` through CubeKit, so the
/// renderer only ever mirrors a state the model vouches for.
@MainActor
public final class MovePlayer: ObservableObject {

    /// Number of moves applied so far (0 = initial state, `moves.count` = end).
    @Published public private(set) var index: Int = 0
    @Published public private(set) var isPlaying: Bool = false

    public let moves: [Move]
    public let initialState: CubeState
    public private(set) var state: CubeState

    /// Seconds per quarter/half turn animation.
    public var stepDuration: TimeInterval = 0.3

    private weak var controller: CubeAnimating?

    public init(initialState: CubeState = .solved, moves: [Move]) {
        self.initialState = initialState
        self.state = initialState
        self.moves = moves
    }

    /// Connect a rendering surface and paint the current state onto it.
    public func attach(_ controller: CubeAnimating) {
        self.controller = controller
        controller.repaint(from: state)
    }

    public var isAtEnd: Bool { index >= moves.count }
    public var isAtStart: Bool { index == 0 }

    /// Play the next queued move.
    public func stepForward() async {
        guard index < moves.count else { return }
        let move = moves[index]
        let next = state.applying(move)
        await controller?.animate(move, resultingState: next, duration: stepDuration)
        state = next
        index += 1
    }

    /// Undo the most recently played move.
    public func stepBackward() async {
        guard index > 0 else { return }
        index -= 1
        let inverse = moves[index].inverse
        let previous = state.applying(inverse)
        await controller?.animate(inverse, resultingState: previous, duration: stepDuration)
        state = previous
    }

    /// Play through the remaining moves. Stops at the end or when `pause()` is
    /// called.
    public func play() {
        guard !isPlaying else { return }
        isPlaying = true
        Task { @MainActor in
            while isPlaying && index < moves.count {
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
