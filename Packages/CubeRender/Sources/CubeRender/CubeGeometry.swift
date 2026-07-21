import CubeKit

/// The pure, platform-free geometry that ties CubeKit's flat facelet indices to
/// 3D cubie positions. No SceneKit here, so this is fully unit-testable.
///
/// Coordinate frame (each axis ∈ {-1, 0, +1}):
/// - **x**: L (−1) → R (+1)
/// - **y**: D (−1) → U (+1)
/// - **z**: B (−1) → F (+1)
///
/// The cube is 26 "slots" (all grid points except the hidden core). A turn is
/// animated by rotating a slot layer; colors are always repainted from
/// `CubeState.facelets` afterward, so this file only needs to answer *where*
/// each sticker lives, never *what color* it is.
public enum CubeGeometry {

    /// A fixed grid position holding one cubie. Corners have 3 non-zero axes,
    /// edges 2, centers 1.
    public struct Slot: Hashable, Sendable {
        public let x: Int
        public let y: Int
        public let z: Int

        public init(_ x: Int, _ y: Int, _ z: Int) {
            self.x = x
            self.y = y
            self.z = z
        }

        /// How many stickers this slot shows (3 = corner, 2 = edge, 1 = center).
        public var nonZeroAxisCount: Int {
            (x != 0 ? 1 : 0) + (y != 0 ? 1 : 0) + (z != 0 ? 1 : 0)
        }
    }

    /// All 26 visible cubie slots (the core (0,0,0) is excluded).
    public static let slots: [Slot] = {
        var out: [Slot] = []
        for x in -1...1 {
            for y in -1...1 {
                for z in -1...1 {
                    if x == 0 && y == 0 && z == 0 { continue }
                    out.append(Slot(x, y, z))
                }
            }
        }
        return out
    }()

    /// The slot that shows facelet `index` (0…53), derived from the same
    /// per-face row/col layout CubeKit uses. See `CubeKit/README.md`.
    public static func slot(forFacelet index: Int) -> Slot {
        precondition((0..<54).contains(index), "facelet index out of range: \(index)")
        let face = Face(rawValue: index / 9)!
        let within = index % 9
        let r = within / 3    // row 0…2
        let c = within % 3    // col 0…2
        switch face {
        case .U: return Slot(c - 1, 1, r - 1)
        case .D: return Slot(c - 1, -1, 1 - r)
        case .F: return Slot(c - 1, 1 - r, 1)
        case .B: return Slot(1 - c, 1 - r, -1)
        case .R: return Slot(1, 1 - r, 1 - c)
        case .L: return Slot(-1, 1 - r, c - 1)
        }
    }

    /// The face whose outward normal this facelet points along (its own face).
    public static func normalFace(forFacelet index: Int) -> Face {
        precondition((0..<54).contains(index), "facelet index out of range: \(index)")
        return Face(rawValue: index / 9)!
    }

    /// The 9 slots that make up a face's layer — the cubies a turn of that face
    /// rotates.
    public static func slots(in face: Face) -> [Slot] {
        slots.filter { s in
            switch face {
            case .U: return s.y == 1
            case .D: return s.y == -1
            case .R: return s.x == 1
            case .L: return s.x == -1
            case .F: return s.z == 1
            case .B: return s.z == -1
            }
        }
    }

    /// `SCNBox` material index for the face with the given outward normal.
    /// SceneKit's box material order is: +Z, +X, −Z, −X, +Y, −Y.
    public static func materialIndex(forNormal face: Face) -> Int {
        switch face {
        case .F: return 0   // +Z  (front)
        case .R: return 1   // +X  (right)
        case .B: return 2   // −Z  (back)
        case .L: return 3   // −X  (left)
        case .U: return 4   // +Y  (top)
        case .D: return 5   // −Y  (bottom)
        }
    }
}
