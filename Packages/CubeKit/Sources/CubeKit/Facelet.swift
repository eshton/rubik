/// Conversions between CubeKit's cubie model and the flat 54-sticker
/// **facelet** representation. Facelets are what the camera scanner produces
/// and what the 3D renderer consumes; the cubie model is what the solver
/// reasons about. See `README.md` for the facelet index layout.
public extension CubeState {

    /// Which absolute facelet index holds the center sticker of a face.
    /// Centers are fixed and define each face's color.
    static func centerIndex(of face: Face) -> Int { face.rawValue * 9 + 4 }

    /// Errors when parsing a facelet array back into a cubie state.
    enum FaceletError: Error, Equatable, Sendable {
        case wrongCount(Int)            // not exactly 54 stickers
        case unresolvableCorner(slot: Int)   // a corner's 3 stickers match no real corner
        case unresolvableEdge(slot: Int)     // an edge's 2 stickers match no real edge
    }

    /// Render this state to 54 facelets (face identities), row-major per face
    /// in `U R F D L B` order.
    var facelets: [Face] {
        // Start from centers; every other sticker is overwritten below.
        var f = [Face](repeating: .U, count: 54)
        for face in Face.allCases {
            f[Self.centerIndex(of: face)] = face
        }
        for slot in 0..<8 {
            let piece = cp[slot], ori = co[slot]
            let colors = Self.cornerColor[piece]
            let positions = Self.cornerFacelet[slot]
            for k in 0..<3 {
                f[positions[(k + ori) % 3]] = colors[k]
            }
        }
        for slot in 0..<12 {
            let piece = ep[slot], ori = eo[slot]
            let colors = Self.edgeColor[piece]
            let positions = Self.edgeFacelet[slot]
            for k in 0..<2 {
                f[positions[(k + ori) % 2]] = colors[k]
            }
        }
        return f
    }

    /// Parse 54 facelets into a cubie state.
    ///
    /// Throws if the count is wrong or a piece's stickers don't correspond to a
    /// real cubie (a misread scan). Note this can still yield a *structurally
    /// impossible* cube (e.g. duplicate pieces from two misreads that happen to
    /// resolve) — call `validate()` afterward to catch those.
    init(facelets f: [Face]) throws {
        guard f.count == 54 else { throw FaceletError.wrongCount(f.count) }

        var cp = [Int](repeating: 0, count: 8)
        var co = [Int](repeating: 0, count: 8)
        var ep = [Int](repeating: 0, count: 12)
        var eo = [Int](repeating: 0, count: 12)

        for slot in 0..<8 {
            let positions = Self.cornerFacelet[slot]
            // Orientation = index of the U/D-colored sticker among the three.
            guard let ori = (0..<3).first(where: { f[positions[$0]] == .U || f[positions[$0]] == .D }) else {
                throw FaceletError.unresolvableCorner(slot: slot)
            }
            let c0 = f[positions[ori]]
            let c1 = f[positions[(ori + 1) % 3]]
            let c2 = f[positions[(ori + 2) % 3]]
            guard let piece = (0..<8).first(where: { Self.cornerColor[$0] == [c0, c1, c2] }) else {
                throw FaceletError.unresolvableCorner(slot: slot)
            }
            cp[slot] = piece
            co[slot] = ori
        }

        for slot in 0..<12 {
            let positions = Self.edgeFacelet[slot]
            let a = f[positions[0]], b = f[positions[1]]
            if let piece = (0..<12).first(where: { Self.edgeColor[$0] == [a, b] }) {
                ep[slot] = piece
                eo[slot] = 0
            } else if let piece = (0..<12).first(where: { Self.edgeColor[$0] == [b, a] }) {
                ep[slot] = piece
                eo[slot] = 1
            } else {
                throw FaceletError.unresolvableEdge(slot: slot)
            }
        }

        self.init(cp: cp, co: co, ep: ep, eo: eo)
    }

    // MARK: - Kociemba facelet tables

    /// Absolute facelet indices of each corner slot's three stickers, in the
    /// same order as `cornerColor`. Slot order: URF UFL ULB UBR DFR DLF DBL DRB.
    static let cornerFacelet: [[Int]] = [
        [8, 9, 20],    // URF: U9 R1 F3
        [6, 18, 38],   // UFL: U7 F1 L3
        [0, 36, 47],   // ULB: U1 L1 B3
        [2, 45, 11],   // UBR: U3 B1 R3
        [29, 26, 15],  // DFR: D3 F9 R7
        [27, 44, 24],  // DLF: D1 L9 F7
        [33, 53, 42],  // DBL: D7 B9 L7
        [35, 17, 51],  // DRB: D9 R9 B7
    ]

    /// Absolute facelet indices of each edge slot's two stickers, in the same
    /// order as `edgeColor`. Slot order: UR UF UL UB DR DF DL DB FR FL BL BR.
    static let edgeFacelet: [[Int]] = [
        [5, 10],   // UR: U6 R2
        [7, 19],   // UF: U8 F2
        [3, 37],   // UL: U4 L2
        [1, 46],   // UB: U2 B2
        [32, 16],  // DR: D6 R8
        [28, 25],  // DF: D2 F8
        [30, 43],  // DL: D4 L8
        [34, 52],  // DB: D8 B8
        [23, 12],  // FR: F6 R4
        [21, 41],  // FL: F4 L6
        [50, 39],  // BL: B6 L4
        [48, 14],  // BR: B4 R6
    ]

    /// Face (color) identity of each corner cubie's three stickers, U/D sticker
    /// first — consistent with `cornerFacelet`.
    static let cornerColor: [[Face]] = [
        [.U, .R, .F], [.U, .F, .L], [.U, .L, .B], [.U, .B, .R],
        [.D, .F, .R], [.D, .L, .F], [.D, .B, .L], [.D, .R, .B],
    ]

    /// Face (color) identity of each edge cubie's two stickers — consistent
    /// with `edgeFacelet`.
    static let edgeColor: [[Face]] = [
        [.U, .R], [.U, .F], [.U, .L], [.U, .B],
        [.D, .R], [.D, .F], [.D, .L], [.D, .B],
        [.F, .R], [.F, .L], [.B, .L], [.B, .R],
    ]
}
