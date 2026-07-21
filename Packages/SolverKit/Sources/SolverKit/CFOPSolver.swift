import CubeKit

/// The public entry point: turns a scrambled `CubeState` into an annotated,
/// staged human-CFOP `Solution` (Cross → F2L → OLL → PLL).
///
/// The solution's `turns` are pure face moves (no rotations) in Phase 2c; the
/// rotation machinery is in place for a later teaching layer to re-present F2L
/// in the natural "do a `y`, then insert" form.
public struct CFOPSolver {
    private let cross = CrossSolver()
    private let f2l = F2LSolver()
    private let lastLayer = LastLayerSolver()

    public init() {}

    /// Solve `scramble`. The returned `Solution.turns` applied to `scramble`
    /// yield a solved cube.
    public func solve(_ scramble: CubeState) -> Solution {
        var state = scramble
        var stages: [SolveStage] = []

        func append(_ kind: SolveStage.Kind, _ moves: [Move], _ explanation: String,
                    caseId: String? = nil, caseName: String? = nil) {
            state = state.applying(moves)
            stages.append(SolveStage(kind: kind, turns: moves.map(Turn.face),
                                     explanation: explanation, caseId: caseId, caseName: caseName))
        }

        append(.cross, cross.solve(state), "Solve the bottom cross.")

        for (index, pair) in f2l.solve(state).enumerated() {
            append(.f2l(pair: index), pair.moves,
                   "Insert F2L pair \(index + 1) of 4.",
                   caseId: pair.caseId, caseName: pair.caseName)
        }

        append(.ollEdges, lastLayer.orientEdges(state),
               "Orient the last-layer edges into a cross.", caseName: "OLL edges")
        append(.ollCorners, lastLayer.orientCorners(state),
               "Orient the last-layer corners.", caseName: "OLL corners")
        append(.permutation, lastLayer.permute(state),
               "Permute the last layer to finish.", caseName: "PLL")

        return Solution(stages: stages)
    }

    /// Convenience: solve a cube described by a scramble sequence.
    public func solve(scramble moves: [Move]) -> Solution {
        solve(CubeState.solved.applying(moves))
    }
}
