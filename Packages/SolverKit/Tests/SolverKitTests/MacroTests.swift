import XCTest
@testable import SolverKit
import CubeKit

/// Validates the last-layer macro algorithms in isolation: each must preserve
/// the first two layers, and the 3-cycles must be pure permutations. These pin
/// down transcription errors precisely (rather than only via the end-to-end
/// solve).
final class MacroTests: XCTestCase {

    private func firstTwoLayersSolved(_ s: CubeState) -> Bool {
        crossSolved(s)
            && [(4, 8), (5, 9), (6, 10), (7, 11)].allSatisfy { slotSolved(s, corner: $0.0, edge: $0.1) }
    }

    func testAllMacrosPreserveFirstTwoLayers() {
        let macros: [(String, [Move])] = [
            ("edgeOrient", LastLayerSolver.edgeOrient),
            ("sune", LastLayerSolver.sune),
            ("antisune", LastLayerSolver.antisune),
            ("cornerCycle", LastLayerSolver.cornerCycle),
            ("edgeCycle", LastLayerSolver.edgeCycle),
        ]
        for (name, macro) in macros {
            let s = CubeState.solved.applying(macro)
            XCTAssertTrue(firstTwoLayersSolved(s), "\(name) disturbed the first two layers")
            XCTAssertTrue(s.isValid, "\(name) produced an invalid cube")
        }
    }

    func testCornerCycleIsAPureCornerThreeCycle() {
        let s = CubeState.solved.applying(LastLayerSolver.cornerCycle)
        // Edges untouched, all orientations zero, D-corners fixed…
        XCTAssertEqual(s.ep, Array(0..<12))
        XCTAssertEqual(s.eo, Array(repeating: 0, count: 12))
        XCTAssertEqual(s.co, Array(repeating: 0, count: 8))
        XCTAssertEqual(Array(s.cp[4...7]), [4, 5, 6, 7])
        // …and the U-corners are permuted (a 3-cycle fixes exactly one).
        XCTAssertNotEqual(Array(s.cp[0...3]), [0, 1, 2, 3])
        XCTAssertEqual(Set(s.cp), Set(0..<8), "must stay a permutation")
    }

    func testEdgeCycleIsAPureEdgeThreeCycle() {
        let s = CubeState.solved.applying(LastLayerSolver.edgeCycle)
        XCTAssertEqual(s.cp, Array(0..<8))
        XCTAssertEqual(s.co, Array(repeating: 0, count: 8))
        XCTAssertEqual(s.eo, Array(repeating: 0, count: 12))
        XCTAssertEqual(Array(s.ep[4...11]), [4, 5, 6, 7, 8, 9, 10, 11])
        XCTAssertNotEqual(Array(s.ep[0...3]), [0, 1, 2, 3])
        XCTAssertEqual(Set(s.ep), Set(0..<12))
    }

    func testSunePreservesEdgeOrientation() {
        // Sune only rearranges corners' orientation/permutation and permutes U
        // edges; it must not flip any edge.
        let s = CubeState.solved.applying(LastLayerSolver.sune)
        XCTAssertEqual(s.eo, Array(repeating: 0, count: 12), "Sune should not flip edges")
    }
}
