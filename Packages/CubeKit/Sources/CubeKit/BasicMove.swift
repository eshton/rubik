/// The permutation + orientation deltas for one clockwise quarter turn of a
/// face. These are the canonical tables from Herbert Kociemba's cube theory.
///
/// Indices follow CubeState's conventions:
/// corners `URF UFL ULB UBR DFR DLF DBL DRB` (0…7),
/// edges   `UR UF UL UB DR DF DL DB FR FL BL BR` (0…11).
///
/// `cp[i]`/`ep[i]` say which slot the piece now in slot `i` came from; `co`/`eo`
/// are the orientation changes added on top. Only these six clockwise tables
/// are stored — `'` and `2` come from repeating the quarter turn.
struct BasicMove {
    let cp: [Int]
    let co: [Int]
    let ep: [Int]
    let eo: [Int]

    static func table(for face: Face) -> BasicMove {
        switch face {
        case .U: return u
        case .R: return r
        case .F: return f
        case .D: return d
        case .L: return l
        case .B: return b
        }
    }

    // U: cp {UBR,URF,UFL,ULB, DFR,DLF,DBL,DRB}; only the top layer moves.
    static let u = BasicMove(
        cp: [3, 0, 1, 2, 4, 5, 6, 7],
        co: [0, 0, 0, 0, 0, 0, 0, 0],
        ep: [3, 0, 1, 2, 4, 5, 6, 7, 8, 9, 10, 11],
        eo: [0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0]
    )

    // R: twists the four R-layer corners (co sum ≡ 0 mod 3), no edge flips.
    static let r = BasicMove(
        cp: [4, 1, 2, 0, 7, 5, 6, 3],
        co: [2, 0, 0, 1, 1, 0, 0, 2],
        ep: [8, 1, 2, 3, 11, 5, 6, 7, 4, 9, 10, 0],
        eo: [0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0]
    )

    // F: twists the four F-layer corners and flips the four F-layer edges.
    static let f = BasicMove(
        cp: [1, 5, 2, 3, 0, 4, 6, 7],
        co: [1, 2, 0, 0, 2, 1, 0, 0],
        ep: [0, 9, 2, 3, 4, 8, 6, 7, 1, 5, 10, 11],
        eo: [0, 1, 0, 0, 0, 1, 0, 0, 1, 1, 0, 0]
    )

    // D: only the bottom layer moves.
    static let d = BasicMove(
        cp: [0, 1, 2, 3, 5, 6, 7, 4],
        co: [0, 0, 0, 0, 0, 0, 0, 0],
        ep: [0, 1, 2, 3, 5, 6, 7, 4, 8, 9, 10, 11],
        eo: [0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0]
    )

    // L: twists the four L-layer corners, no edge flips.
    static let l = BasicMove(
        cp: [0, 2, 6, 3, 4, 1, 5, 7],
        co: [0, 1, 2, 0, 0, 2, 1, 0],
        ep: [0, 1, 10, 3, 4, 5, 9, 7, 8, 2, 6, 11],
        eo: [0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0]
    )

    // B: twists the four B-layer corners and flips the four B-layer edges.
    static let b = BasicMove(
        cp: [0, 1, 3, 7, 4, 5, 2, 6],
        co: [0, 0, 1, 2, 0, 0, 2, 1],
        ep: [0, 1, 2, 11, 4, 5, 6, 10, 8, 9, 3, 7],
        eo: [0, 0, 0, 1, 0, 0, 0, 1, 0, 0, 1, 1]
    )
}
