import CubeKit

/// Solves the bottom (D-layer) cross with IDA* over all six faces, guided by the
/// max of the four cross edges' exact single-edge distances.
struct CrossSolver {
    private let edges = [4, 5, 6, 7]   // DR DF DL DB
    private let tables: [EdgeDistance]

    init() {
        let alphabet = Move.allBasic.map(MoveTransition.init)
        tables = edges.map { EdgeDistance(piece: $0, alphabet: alphabet) }
    }

    func solve(_ state: CubeState) -> [Move] {
        let tables = self.tables
        let ida = IDAStar(
            alphabet: Move.allBasic,
            goal: crossSolved,
            heuristic: { s in tables.map { $0.value(in: s) }.max() ?? 0 },
            maxBound: 10
        )
        return ida.solve(state) ?? []
    }
}

/// Result of solving one F2L pair.
struct F2LPairResult {
    let corner: Int
    let edge: Int
    let moves: [Move]
    let state: CubeState
    let caseId: String
    let caseName: String
}

/// Solves the four F2L pairs in order. Each pair is inserted with IDA* over the
/// five non-D faces (so the cross axis is preserved), with the goal requiring
/// the cross *and* every already-solved pair to remain intact — which lets the
/// search extract a buried piece and restore anything it disturbs. The
/// heuristic is the max of the exact distances for the cross edges, the
/// already-solved pairs, and the pair being placed, so disturbing solved work
/// is penalized.
struct F2LSolver {
    private let slots = [(4, 8), (5, 9), (6, 10), (7, 11)]   // (corner, edge): FR FL BL BR
    private let alphabet: [Move]
    private let crossTables: [EdgeDistance]
    private let pairTables: [PairDistance]

    init() {
        alphabet = Move.allBasic.filter { $0.face != .D }
        let transitions = alphabet.map(MoveTransition.init)
        crossTables = [4, 5, 6, 7].map { EdgeDistance(piece: $0, alphabet: transitions) }
        pairTables = slots.map { PairDistance(corner: $0.0, edge: $0.1, alphabet: transitions) }
    }

    func solve(_ start: CubeState) -> [F2LPairResult] {
        var state = start
        var results: [F2LPairResult] = []

        for k in 0..<slots.count {
            let (corner, edge) = slots[k]
            let (caseId, caseName) = descriptor(of: state, corner: corner, edge: edge)

            let crossTables = self.crossTables
            let pairTables = self.pairTables
            let slots = self.slots
            let solvedThrough = k

            let ida = IDAStar(
                alphabet: alphabet,
                goal: { s in
                    guard crossSolved(s) else { return false }
                    for j in 0...solvedThrough where !slotSolved(s, corner: slots[j].0, edge: slots[j].1) {
                        return false
                    }
                    return true
                },
                heuristic: { s in
                    var h = crossTables.map { $0.value(in: s) }.max() ?? 0
                    for j in 0...solvedThrough {
                        h = max(h, pairTables[j].value(in: s))
                    }
                    return h
                },
                maxBound: 16
            )

            let moves = ida.solve(state) ?? []
            state = state.applying(moves)
            results.append(F2LPairResult(corner: corner, edge: edge, moves: moves,
                                         state: state, caseId: caseId, caseName: caseName))
        }
        return results
    }

    /// A lightweight, stable descriptor of the pair's starting configuration —
    /// enough to key drills and label the stage until the full 41-case catalog
    /// lands (a Phase 4 data task).
    private func descriptor(of s: CubeState, corner: Int, edge: Int) -> (id: String, name: String) {
        let cornerPos = s.cp.firstIndex(of: corner)!
        let cornerOri = s.co[cornerPos]
        let edgePos = s.ep.firstIndex(of: edge)!
        let edgeOri = s.eo[edgePos]

        if slotSolved(s, corner: corner, edge: edge) {
            return ("F2L-solved", "Already solved")
        }
        let cornerInU = (0..<4).contains(cornerPos)
        let edgeInU = (0..<4).contains(edgePos)
        let where_: String
        switch (cornerInU, edgeInU) {
        case (true, true): where_ = "both in top layer"
        case (true, false): where_ = "corner up, edge in a slot"
        case (false, true): where_ = "corner in a slot, edge up"
        case (false, false): where_ = "both in slots"
        }
        let id = "F2L-c\(cornerPos).\(cornerOri)-e\(edgePos).\(edgeOri)"
        return (id, "Pair — \(where_)")
    }
}
