import XCTest
@testable import SolverKit
import CubeKit

final class CFOPSolverTests: XCTestCase {

    /// The anchor test: for many random scrambles, applying the solution's turns
    /// returns a solved cube. If the whole pipeline (cross + F2L + last layer)
    /// solves random cubes, every stage is correct.
    func testSolvesRandomScrambles() {
        let solver = CFOPSolver()
        var rng = SeededGenerator(seed: 1)
        for i in 0..<40 {
            let (scramble, _) = CubeState.scramble(length: 25, using: &rng)
            let solution = solver.solve(scramble)
            let result = scramble.applying(solution.turns)
            XCTAssertTrue(result.isSolved, "scramble #\(i) was not solved (moves: \(solution.moveCount))")
        }
    }

    func testAlreadySolvedNeedsNoMoves() {
        let solution = CFOPSolver().solve(.solved)
        XCTAssertTrue(CubeState.solved.applying(solution.turns).isSolved)
        XCTAssertEqual(solution.turns.count, 0)
    }

    func testSolveFromScrambleSequence() {
        let solver = CFOPSolver()
        let scrambleMoves = [Move](sequence: "R U R' U' F2 L' B D2 R'")!
        let solution = solver.solve(scramble: scrambleMoves)
        let start = CubeState.solved.applying(scrambleMoves)
        XCTAssertTrue(start.applying(solution.turns).isSolved)
    }

    /// Stage-by-stage invariants: the cross stage leaves the D-cross solved, and
    /// after the four F2L stages the first two layers are complete.
    func testStageInvariants() {
        let solver = CFOPSolver()
        var rng = SeededGenerator(seed: 7)
        for _ in 0..<10 {
            let (scramble, _) = CubeState.scramble(length: 25, using: &rng)
            let solution = solver.solve(scramble)

            var state = scramble
            var f2lDone = 0
            for stage in solution.stages {
                state = state.applying(stage.turns)
                switch stage.kind {
                case .cross:
                    XCTAssertTrue(crossSolved(state), "cross not solved after cross stage")
                case .f2l:
                    f2lDone += 1
                case .ollEdges, .ollCorners, .permutation:
                    break
                }
                if case .f2l = stage.kind, f2lDone == 4 {
                    let slots = [(4, 8), (5, 9), (6, 10), (7, 11)]
                    for (c, e) in slots {
                        XCTAssertTrue(slotSolved(state, corner: c, edge: e),
                                      "F2L slot (\(c),\(e)) not solved after F2L")
                    }
                    XCTAssertTrue(crossSolved(state))
                }
            }
            XCTAssertTrue(state.isSolved)
        }
    }

    func testEveryStageHasTurnsAccountedFor() {
        let solution = CFOPSolver().solve(scramble: [Move](sequence: "F R U2 B' L D R2 U")!)
        XCTAssertEqual(solution.turns.count, solution.stages.flatMap(\.turns).count)
        XCTAssertEqual(solution.stages.filter { if case .f2l = $0.kind { return true } else { return false } }.count, 4)
    }
}
