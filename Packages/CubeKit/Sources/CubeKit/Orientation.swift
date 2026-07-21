/// How the whole cube is currently held in space — an element of the cube's
/// 24-element rotation group.
///
/// CubeKit keeps `cp/co/ep/eo` in the cube's **body frame** (relative to its own
/// centers). `Orientation` records the mapping from those body faces to the six
/// fixed **space** positions (U top, D bottom, F front, …). A whole-cube
/// rotation changes only the orientation — it never moves a piece relative to
/// the centers — which is why a solved cube stays solved after a `y`.
///
/// At `identity`, every body face sits at its like-named space position, so all
/// face turns behave exactly as they did before orientation existed.
public struct Orientation: Equatable, Sendable, Hashable {
    /// `bodyOfSpace[s.rawValue]` = the body face currently occupying space
    /// position `s`.
    public var bodyOfSpace: [Face]

    public init(bodyOfSpace: [Face]) {
        precondition(bodyOfSpace.count == 6, "orientation needs all six faces")
        self.bodyOfSpace = bodyOfSpace
    }

    /// The home grip: body face X at space position X.
    public static let identity = Orientation(bodyOfSpace: Face.allCases)

    /// The body face currently at the given space position. A logical face turn
    /// (`R` = "turn whatever is on the right") applies to *this* body face.
    public func bodyFace(forSpace space: Face) -> Face {
        bodyOfSpace[space.rawValue]
    }

    /// Reorient by one clockwise quarter turn about an axis.
    ///
    /// A rotation moves the body at space `src[dest]` into space `dest`; the
    /// per-axis `src` tables are the inverse permutations of the clockwise
    /// whole-cube spins, derived to match CubeKit's face-turn directions
    /// (e.g. `y` follows `U`, sending the front face to the left).
    func rotatedQuarter(about axis: Rotation.Axis) -> Orientation {
        let src = Self.quarterSource(for: axis)
        var next = bodyOfSpace
        for dest in 0..<6 {
            next[dest] = bodyOfSpace[src[dest]]
        }
        return Orientation(bodyOfSpace: next)
    }

    /// Apply a full rotation (handles `'` and `2`).
    public func applying(_ rotation: Rotation) -> Orientation {
        var o = self
        for _ in 0..<rotation.quarterTurns {
            o = o.rotatedQuarter(about: rotation.axis)
        }
        return o
    }

    /// For each destination space position (raw U R F D L B), the source space
    /// position whose body face lands there after one clockwise quarter turn.
    /// - `x` follows `R`: F→U→B→D→F (R, L fixed).
    /// - `y` follows `U`: F→L→B→R→F (U, D fixed).
    /// - `z` follows `F`: U→R→D→L→U (F, B fixed).
    static func quarterSource(for axis: Rotation.Axis) -> [Int] {
        switch axis {
        case .x: return [2, 1, 3, 5, 4, 0]   // U←F, R←R, F←D, D←B, L←L, B←U
        case .y: return [0, 5, 1, 3, 2, 4]   // U←U, R←B, F←R, D←D, L←F, B←L
        case .z: return [4, 0, 2, 1, 3, 5]   // U←L, R←U, F←F, D←R, L←D, B←B
        }
    }
}
