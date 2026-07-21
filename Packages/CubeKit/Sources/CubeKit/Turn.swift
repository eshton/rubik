/// A single element of a solve: either a face `Move` or a whole-cube
/// `Rotation`. Solutions are sequences of `Turn`s so the teaching output can
/// mix natural `y`-rotations with face turns.
///
/// (Wide turns `Rw`/`r` and slice turns `M E S` are a documented follow-up —
/// the intuitive F2L set and the 2-look last layer use only face turns and
/// rotations.)
public enum Turn: Equatable, Sendable, Hashable {
    case face(Move)
    case rotation(Rotation)

    public var notation: String {
        switch self {
        case .face(let move): return move.notation
        case .rotation(let rotation): return rotation.notation
        }
    }

    public var inverse: Turn {
        switch self {
        case .face(let move): return .face(move.inverse)
        case .rotation(let rotation): return .rotation(rotation.inverse)
        }
    }

    /// Parse a single token, trying a face move first then a rotation.
    public init?(notation token: Substring) {
        if let move = Move(notation: token) {
            self = .face(move)
        } else if let rotation = Rotation(notation: token) {
            self = .rotation(rotation)
        } else {
            return nil
        }
    }

    public init?(notation token: String) {
        self.init(notation: Substring(token))
    }
}

public extension Array where Element == Turn {
    /// Parse a whitespace-separated turn sequence, e.g. `"y R U R' y'"`.
    init?(turnSequence: String) {
        var turns: [Turn] = []
        for token in turnSequence.split(whereSeparator: { $0 == " " || $0 == "\t" || $0 == "\n" }) {
            guard let turn = Turn(notation: token) else { return nil }
            turns.append(turn)
        }
        self = turns
    }

    /// The sequence that undoes this one.
    var inverse: [Turn] {
        reversed().map(\.inverse)
    }

    var notation: String {
        map(\.notation).joined(separator: " ")
    }
}
