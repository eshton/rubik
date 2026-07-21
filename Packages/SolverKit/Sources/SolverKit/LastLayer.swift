import CubeKit

/// Solves the last layer (U) in the classic **2-look** shape, but instead of
/// recognizing 57 OLL / 21 PLL cases it drives a tiny set of well-known,
/// first-two-layers-preserving macro algorithms with a small BFS over AUF +
/// macro applications:
///
/// 1. orient U edges (→ U cross) with the OLL edge alg,
/// 2. orient U corners with Sune / Anti-Sune,
/// 3. permute the layer with a corner 3-cycle (A-perm) and an edge 3-cycle
///    (U-perm), searching to a full solve.
///
/// Correctness needs only that these macros are transcribed correctly and that
/// the set can reach every case within the search depth — both checked by the
/// macro-property tests and the end-to-end solve test. No per-case recognition
/// to get wrong.
struct LastLayerSolver {
    static let edgeOrient = [Move](sequence: "F R U R' U' F'")!
    static let sune = [Move](sequence: "R U R' U R U2 R'")!
    static let antisune = [Move](sequence: "R U2 R' U' R U' R'")!
    static let cornerCycle = [Move](sequence: "R' F R' B2 R F' R' B2 R2")!   // A-perm
    static let edgeCycle = [Move](sequence: "R U' R U R U R U' R' U' R2")!   // U-perm

    private let aufs: [[Move]] = [
        [],
        [Move(face: .U, direction: .clockwise)],
        [Move(face: .U, direction: .double)],
        [Move(face: .U, direction: .counterClockwise)],
    ]

    /// Orient the last-layer edges into a U cross.
    func orientEdges(_ s: CubeState) -> [Move] {
        reduce(from: s, macros: [[], Self.edgeOrient],
               subgoal: { st in (0..<4).allSatisfy { st.eo[$0] == 0 } },
               maxApplications: 3) ?? []
    }

    /// Orient the last-layer corners (edges stay oriented — Sune preserves them).
    func orientCorners(_ s: CubeState) -> [Move] {
        reduce(from: s, macros: [[], Self.sune, Self.antisune],
               subgoal: { st in (0..<4).allSatisfy { st.co[$0] == 0 } },
               maxApplications: 5) ?? []
    }

    /// Permute the oriented last layer to a full solve (corners + edges + AUF).
    func permute(_ s: CubeState) -> [Move] {
        reduce(from: s, macros: [[], Self.cornerCycle, Self.edgeCycle],
               subgoal: { $0.isSolved },
               maxApplications: 8) ?? []
    }

    /// BFS over sequences of (AUF · macro), deduping visited states, until the
    /// subgoal holds. All macros preserve the first two layers, so this only
    /// ever rearranges the U layer.
    private func reduce(from start: CubeState, macros: [[Move]],
                        subgoal: (CubeState) -> Bool, maxApplications: Int) -> [Move]? {
        if subgoal(start) { return [] }
        struct Node { let state: CubeState; let moves: [Move] }
        var visited: Set<CubeState> = [start]
        var frontier = [Node(state: start, moves: [])]

        for _ in 0..<maxApplications {
            var next: [Node] = []
            for node in frontier {
                for auf in aufs {
                    for macro in macros {
                        let seq = auf + macro
                        if seq.isEmpty { continue }
                        let ns = node.state.applying(seq)
                        if subgoal(ns) { return node.moves + seq }
                        if visited.insert(ns).inserted {
                            next.append(Node(state: ns, moves: node.moves + seq))
                        }
                    }
                }
            }
            frontier = next
        }
        return nil
    }
}
