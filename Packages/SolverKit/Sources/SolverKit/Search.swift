import CubeKit

// MARK: - Goal predicates (shared by the stage solvers)

/// The four bottom (D-layer) cross edges are home and oriented.
func crossSolved(_ s: CubeState) -> Bool {
    [4, 5, 6, 7].allSatisfy { s.ep[$0] == $0 && s.eo[$0] == 0 }
}

/// A given F2L slot's corner and edge are both home and oriented.
func slotSolved(_ s: CubeState, corner: Int, edge: Int) -> Bool {
    s.cp[corner] == corner && s.co[corner] == 0
        && s.ep[edge] == edge && s.eo[edge] == 0
}

// MARK: - Per-move reduced transitions

/// How a single face `Move` moves and re-orients each piece *position*,
/// precomputed by applying the move to a solved cube. Used to build pattern
/// databases over small sub-states cheaply (no full-cube BFS needed).
struct MoveTransition {
    let edgeDest: [Int]     // position p → position after the move
    let edgeFlip: [Int]     // added edge orientation (mod 2) for the piece from p
    let cornerDest: [Int]
    let cornerTwist: [Int]  // added corner orientation (mod 3) for the piece from p

    init(_ move: Move) {
        let m = CubeState.solved.applying(move)
        var ed = [Int](repeating: 0, count: 12)
        var ef = [Int](repeating: 0, count: 12)
        for i in 0..<12 { ed[m.ep[i]] = i; ef[m.ep[i]] = m.eo[i] }
        var cd = [Int](repeating: 0, count: 8)
        var ct = [Int](repeating: 0, count: 8)
        for i in 0..<8 { cd[m.cp[i]] = i; ct[m.cp[i]] = m.co[i] }
        edgeDest = ed; edgeFlip = ef; cornerDest = cd; cornerTwist = ct
    }
}

// MARK: - Pattern databases (admissible heuristics)

/// Exact distance for a single edge (position × orientation, 24 states) to reach
/// home, under a given move alphabet. A max over several such tables is an
/// admissible heuristic.
struct EdgeDistance {
    let piece: Int
    private let dist: [Int]   // index = pos*2 + ori

    init(piece: Int, alphabet: [MoveTransition]) {
        self.piece = piece
        var d = [Int](repeating: -1, count: 24)
        d[piece * 2] = 0
        var frontier = [(piece, 0)]
        while !frontier.isEmpty {
            var next: [(Int, Int)] = []
            for (p, o) in frontier {
                let base = d[p * 2 + o]
                for t in alphabet {
                    let np = t.edgeDest[p]
                    let no = (o + t.edgeFlip[p]) % 2
                    let key = np * 2 + no
                    if d[key] == -1 { d[key] = base + 1; next.append((np, no)) }
                }
            }
            frontier = next
        }
        dist = d
    }

    func value(in s: CubeState) -> Int {
        let p = s.ep.firstIndex(of: piece)!
        let v = dist[p * 2 + s.eo[p]]
        return v < 0 ? 0 : v
    }
}

/// Exact distance for one F2L corner+edge pair (≤576 reduced states) to reach
/// its solved slot, under a move alphabet. Admissible for placing that pair.
struct PairDistance {
    let corner: Int
    let edge: Int
    private let dist: [Int]

    private static func encode(_ cp: Int, _ co: Int, _ ep: Int, _ eo: Int) -> Int {
        ((cp * 3 + co) * 12 + ep) * 2 + eo
    }

    init(corner: Int, edge: Int, alphabet: [MoveTransition]) {
        self.corner = corner
        self.edge = edge
        var d = [Int](repeating: -1, count: 8 * 3 * 12 * 2)
        let start = Self.encode(corner, 0, edge, 0)
        d[start] = 0
        var frontier = [(corner, 0, edge, 0)]
        while !frontier.isEmpty {
            var next: [(Int, Int, Int, Int)] = []
            for (cp, co, ep, eo) in frontier {
                let base = d[Self.encode(cp, co, ep, eo)]
                for t in alphabet {
                    let ncp = t.cornerDest[cp]
                    let nco = (co + t.cornerTwist[cp]) % 3
                    let nep = t.edgeDest[ep]
                    let neo = (eo + t.edgeFlip[ep]) % 2
                    let key = Self.encode(ncp, nco, nep, neo)
                    if d[key] == -1 { d[key] = base + 1; next.append((ncp, nco, nep, neo)) }
                }
            }
            frontier = next
        }
        dist = d
    }

    func value(in s: CubeState) -> Int {
        let cp = s.cp.firstIndex(of: corner)!
        let ep = s.ep.firstIndex(of: edge)!
        let v = dist[Self.encode(cp, s.co[cp], ep, s.eo[ep])]
        return v < 0 ? 0 : v
    }
}

// MARK: - IDA* search

/// Iterative-deepening A* over a face-move alphabet, guided by an admissible
/// heuristic. Finds the shortest turn sequence to a goal.
struct IDAStar {
    let alphabet: [Move]
    let goal: (CubeState) -> Bool
    let heuristic: (CubeState) -> Int
    let maxBound: Int

    func solve(_ start: CubeState) -> [Move]? {
        if goal(start) { return [] }
        var bound = max(1, heuristic(start))
        while bound <= maxBound {
            var path: [Move] = []
            if dfs(start, 0, bound, nil, &path) { return path }
            bound += 1
        }
        return nil
    }

    private func dfs(_ s: CubeState, _ g: Int, _ bound: Int, _ last: Face?, _ path: inout [Move]) -> Bool {
        if goal(s) { return true }
        if g + heuristic(s) > bound { return false }
        for m in alphabet where m.face != last {
            path.append(m)
            if dfs(s.applying(m), g + 1, bound, m.face, &path) { return true }
            path.removeLast()
        }
        return false
    }
}
