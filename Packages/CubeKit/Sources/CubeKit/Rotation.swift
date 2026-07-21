/// A whole-cube rotation in Singmaster notation: `x y z` with `'`/`2`.
///
/// Rotations reorient the cube without turning any layer — they change only the
/// `Orientation`, never a piece's place relative to the centers. F2L is taught
/// with them ("do a `y`, then insert"), so the solver emits them directly.
public struct Rotation: Equatable, Sendable, Hashable {
    /// Rotation axis, each following the like-positioned face's direction:
    /// `x`↔`R`, `y`↔`U`, `z`↔`F`.
    public enum Axis: String, Sendable, Hashable, CaseIterable {
        case x, y, z
    }

    public let axis: Axis
    public let direction: Move.Direction

    public init(axis: Axis, direction: Move.Direction) {
        self.axis = axis
        self.direction = direction
    }

    /// Clockwise quarter turns this represents (1, 2 or 3).
    public var quarterTurns: Int {
        switch direction {
        case .clockwise: return 1
        case .double: return 2
        case .counterClockwise: return 3
        }
    }

    public var inverse: Rotation {
        switch direction {
        case .clockwise: return Rotation(axis: axis, direction: .counterClockwise)
        case .counterClockwise: return Rotation(axis: axis, direction: .clockwise)
        case .double: return self
        }
    }

    public var notation: String {
        switch direction {
        case .clockwise: return axis.rawValue
        case .counterClockwise: return axis.rawValue + "'"
        case .double: return axis.rawValue + "2"
        }
    }

    /// Parse a single rotation token such as `"x"`, `"y'"`, `"z2"`.
    public init?(notation token: Substring) {
        guard let first = token.first, let axis = Axis(rawValue: String(first)) else { return nil }
        switch token.dropFirst() {
        case "": self.init(axis: axis, direction: .clockwise)
        case "'", "’": self.init(axis: axis, direction: .counterClockwise)
        case "2": self.init(axis: axis, direction: .double)
        default: return nil
        }
    }

    public init?(notation token: String) {
        self.init(notation: Substring(token))
    }
}
