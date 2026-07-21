/// A cube state at the **cubie level**: where each corner/edge cubie sits and
/// how it is twisted/flipped. This is CubeKit's source of truth.
///
/// Corners are indexed `URF UFL ULB UBR DFR DLF DBL DRB` (0…7) and edges
/// `UR UF UL UB DR DF DL DB FR FL BL BR` (0…11), matching Kociemba's
/// conventions.
///
/// - `cp[i]` = index of the corner cubie currently in slot `i`.
/// - `co[i]` = its orientation, 0/1/2 (clockwise twists from solved, measured
///   about the U/D axis).
/// - `ep[i]` = index of the edge cubie currently in slot `i`.
/// - `eo[i]` = its orientation, 0/1 (flipped or not).
public struct CubeState: Equatable, Sendable, Hashable {
    public var cp: [Int]   // corner permutation, length 8
    public var co: [Int]   // corner orientation, length 8, each 0…2
    public var ep: [Int]   // edge permutation,   length 12
    public var eo: [Int]   // edge orientation,   length 12, each 0…1

    /// How the cube is currently held (see `Orientation`). Pieces are stored in
    /// the body frame; face turns are interpreted through this, and whole-cube
    /// rotations change only this. Defaults to the home grip.
    public var orientation: Orientation

    public init(cp: [Int], co: [Int], ep: [Int], eo: [Int], orientation: Orientation = .identity) {
        self.cp = cp
        self.co = co
        self.ep = ep
        self.eo = eo
        self.orientation = orientation
    }

    /// The solved cube.
    public static let solved = CubeState(
        cp: Array(0..<8),
        co: Array(repeating: 0, count: 8),
        ep: Array(0..<12),
        eo: Array(repeating: 0, count: 12)
    )

    /// Whether the pieces are home — a solved cube is solved no matter how it's
    /// held, so this deliberately ignores `orientation`.
    public var isSolved: Bool {
        cp == CubeState.solved.cp && co == CubeState.solved.co
            && ep == CubeState.solved.ep && eo == CubeState.solved.eo
    }

    /// Whether the cube is both solved and back in the home grip.
    public var isHomeOriented: Bool { orientation == .identity }

    // MARK: - Applying moves

    /// Apply one basic (clockwise quarter) turn table to this state.
    ///
    /// A move `m` transforms a state `s` by composition: the cubie that ends up
    /// in slot `i` is whatever `s` had in slot `m.cp[i]`, and orientations add
    /// modulo 3 (corners) / 2 (edges). Repeating this is how `'` and `2` work.
    func applyingBasic(_ m: BasicMove) -> CubeState {
        var n = self   // preserves orientation
        for i in 0..<8 {
            let src = m.cp[i]
            n.cp[i] = cp[src]
            n.co[i] = (co[src] + m.co[i]) % 3
        }
        for i in 0..<12 {
            let src = m.ep[i]
            n.ep[i] = ep[src]
            n.eo[i] = (eo[src] + m.eo[i]) % 2
        }
        return n
    }

    /// Apply a single face `Move` (handles `'` and `2` by repeating quarter
    /// turns). The logical face is resolved through the current `orientation` to
    /// the body face actually in that space position — at the home grip this is
    /// the identity, so behavior matches a cube with no orientation tracking.
    public func applying(_ move: Move) -> CubeState {
        let bodyFace = orientation.bodyFace(forSpace: move.face)
        let table = BasicMove.table(for: bodyFace)
        var state = self
        for _ in 0..<move.quarterTurns {
            state = state.applyingBasic(table)
        }
        return state
    }

    /// Apply a whole-cube rotation — changes only the orientation.
    public func applying(_ rotation: Rotation) -> CubeState {
        var state = self
        state.orientation = orientation.applying(rotation)
        return state
    }

    /// Apply a single `Turn` (face move or rotation).
    public func applying(_ turn: Turn) -> CubeState {
        switch turn {
        case .face(let move): return applying(move)
        case .rotation(let rotation): return applying(rotation)
        }
    }

    /// Apply a sequence of moves in order.
    public func applying(_ moves: [Move]) -> CubeState {
        moves.reduce(self) { $0.applying($1) }
    }

    /// Apply a sequence of turns in order.
    public func applying(_ turns: [Turn]) -> CubeState {
        turns.reduce(self) { $0.applying($1) }
    }

    /// Apply a move sequence written in Singmaster notation, e.g. `"R U R' U'"`.
    /// Traps on malformed input; use `[Move](sequence:)` to validate first.
    public func applying(sequence: String) -> CubeState {
        guard let moves = [Move](sequence: sequence) else {
            preconditionFailure("Invalid move sequence: \(sequence)")
        }
        return applying(moves)
    }

    /// Apply a turn sequence that may include rotations, e.g. `"y R U R' y'"`.
    /// Traps on malformed input; use `[Turn](turnSequence:)` to validate first.
    public func applying(turnSequence: String) -> CubeState {
        guard let turns = [Turn](turnSequence: turnSequence) else {
            preconditionFailure("Invalid turn sequence: \(turnSequence)")
        }
        return applying(turns)
    }

    // MARK: - Scrambling

    /// A random scramble of `length` moves that never turns the same face twice
    /// in a row. Returns both the resulting state and the moves used.
    public static func scramble(
        length: Int = 25,
        using generator: inout some RandomNumberGenerator
    ) -> (state: CubeState, moves: [Move]) {
        var moves: [Move] = []
        moves.reserveCapacity(length)
        var lastFace: Face?
        while moves.count < length {
            let face = Face.allCases.randomElement(using: &generator)!
            if face == lastFace { continue }
            let directions: [Move.Direction] = [.clockwise, .counterClockwise, .double]
            let direction = directions.randomElement(using: &generator)!
            moves.append(Move(face: face, direction: direction))
            lastFace = face
        }
        return (CubeState.solved.applying(moves), moves)
    }

    /// Convenience scramble using the system RNG.
    public static func scramble(length: Int = 25) -> (state: CubeState, moves: [Move]) {
        var rng = SystemRandomNumberGenerator()
        return scramble(length: length, using: &rng)
    }
}
