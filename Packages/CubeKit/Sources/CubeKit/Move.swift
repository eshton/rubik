/// A single face turn in Singmaster notation.
///
/// Phase 0 covers the six basic face turns (`U R F D L B`) with the three
/// standard modifiers: clockwise (`R`), counter-clockwise (`R'`) and double
/// (`R2`). Whole-cube rotations (`x y z`) and wide turns (`r u …`) are deferred
/// to a later phase — see `DESIGN.md`.
public struct Move: Equatable, Sendable, Hashable {
    /// Turn amount, always expressed as a face and a direction.
    public enum Direction: Sendable, Hashable {
        case clockwise
        case counterClockwise
        case double
    }

    public let face: Face
    public let direction: Direction

    public init(face: Face, direction: Direction) {
        self.face = face
        self.direction = direction
    }

    /// Number of clockwise quarter turns this move represents (1, 2 or 3).
    public var quarterTurns: Int {
        switch direction {
        case .clockwise: return 1
        case .double: return 2
        case .counterClockwise: return 3
        }
    }

    /// The move that undoes this one.
    public var inverse: Move {
        switch direction {
        case .clockwise: return Move(face: face, direction: .counterClockwise)
        case .counterClockwise: return Move(face: face, direction: .clockwise)
        case .double: return self
        }
    }

    /// Singmaster notation, e.g. `"R"`, `"U'"`, `"F2"`.
    public var notation: String {
        switch direction {
        case .clockwise: return face.letter
        case .counterClockwise: return face.letter + "'"
        case .double: return face.letter + "2"
        }
    }

    /// Parse a single move token such as `"R"`, `"U'"` or `"F2"`.
    /// Accepts `’` as well as `'` for the prime. Returns `nil` if malformed.
    public init?(notation token: Substring) {
        guard let first = token.first, let face = Face(letter: first) else { return nil }
        let suffix = token.dropFirst()
        switch suffix {
        case "":
            self.init(face: face, direction: .clockwise)
        case "'", "’":
            self.init(face: face, direction: .counterClockwise)
        case "2":
            self.init(face: face, direction: .double)
        default:
            return nil
        }
    }

    public init?(notation token: String) {
        self.init(notation: Substring(token))
    }

    /// The 18 basic moves (6 faces × 3 directions), useful for scrambling.
    public static let allBasic: [Move] = Face.allCases.flatMap { face in
        [Move(face: face, direction: .clockwise),
         Move(face: face, direction: .counterClockwise),
         Move(face: face, direction: .double)]
    }
}

public extension Array where Element == Move {
    /// Parse a whitespace-separated move sequence, e.g. `"R U R' U'"`.
    /// Returns `nil` if any token is malformed.
    init?(sequence: String) {
        var moves: [Move] = []
        for token in sequence.split(whereSeparator: { $0 == " " || $0 == "\t" || $0 == "\n" }) {
            guard let move = Move(notation: token) else { return nil }
            moves.append(move)
        }
        self = moves
    }

    /// The sequence that undoes this one (reversed order, each move inverted).
    var inverse: [Move] {
        reversed().map(\.inverse)
    }

    /// Render back to Singmaster notation, space-separated.
    var notation: String {
        map(\.notation).joined(separator: " ")
    }
}
