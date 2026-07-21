import XCTest
@testable import CubeKit

final class ValidationTests: XCTestCase {

    func testSolvedIsValid() {
        XCTAssertEqual(CubeState.solved.validate(), [])
    }

    /// Twisting a single corner is physically impossible.
    func testSingleCornerTwistIsInvalid() {
        var s = CubeState.solved
        s.co[0] = 1
        XCTAssertEqual(s.validate(), [.cornerTwist])
    }

    /// Flipping a single edge is physically impossible.
    func testSingleEdgeFlipIsInvalid() {
        var s = CubeState.solved
        s.eo[0] = 1
        XCTAssertEqual(s.validate(), [.edgeFlip])
    }

    /// Swapping two corners (odd permutation) without a matching edge swap
    /// violates permutation parity.
    func testTwoCornerSwapIsInvalid() {
        var s = CubeState.solved
        s.cp.swapAt(0, 1)
        XCTAssertEqual(s.validate(), [.permutationParity])
    }

    /// Swapping two edges without a matching corner swap likewise fails parity.
    func testTwoEdgeSwapIsInvalid() {
        var s = CubeState.solved
        s.ep.swapAt(0, 1)
        XCTAssertEqual(s.validate(), [.permutationParity])
    }

    /// Swapping a corner pair *and* an edge pair keeps parity consistent → valid.
    func testMatchedCornerAndEdgeSwapIsValid() {
        var s = CubeState.solved
        s.cp.swapAt(0, 1)
        s.ep.swapAt(0, 1)
        XCTAssertTrue(s.isValid)
    }

    func testNonPermutationIsInvalid() {
        var s = CubeState.solved
        s.cp[0] = 1   // now two 1s, no 0
        XCTAssertEqual(s.validate(), [.notAPermutation])
    }

    func testMalformedArraysAreInvalid() {
        let s = CubeState(cp: [0, 1, 2], co: [0], ep: [], eo: [])
        let errors = s.validate()
        XCTAssertTrue(errors.contains(.malformedCorners))
        XCTAssertTrue(errors.contains(.malformedEdges))
    }

    func testOrientationOutOfRangeIsMalformed() {
        var s = CubeState.solved
        s.co[0] = 3   // valid twists are 0…2
        XCTAssertTrue(s.validate().contains(.malformedCorners))
    }

    func testParityHelper() {
        XCTAssertFalse(CubeState.parity([0, 1, 2, 3]))            // identity: even
        XCTAssertTrue(CubeState.parity([1, 0, 2, 3]))             // one swap: odd
        XCTAssertFalse(CubeState.parity([1, 0, 3, 2]))            // two swaps: even
    }
}
