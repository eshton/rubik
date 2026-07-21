import XCTest
@testable import CubeKit

final class CubeStateTests: XCTestCase {

    // MARK: - Basics

    func testSolvedIsSolvedAndValid() {
        XCTAssertTrue(CubeState.solved.isSolved)
        XCTAssertTrue(CubeState.solved.isValid)
    }

    func testSingleTurnIsNotSolved() {
        for face in Face.allCases {
            let s = CubeState.solved.applying(Move(face: face, direction: .clockwise))
            XCTAssertFalse(s.isSolved, "\(face.letter) alone should not be solved")
            XCTAssertTrue(s.isValid, "\(face.letter) should still be a valid cube")
        }
    }

    // MARK: - External-truth move orders

    /// Any quarter turn has order 4.
    func testQuarterTurnOrderIsFour() {
        for face in Face.allCases {
            let m = Move(face: face, direction: .clockwise)
            var s = CubeState.solved
            for i in 1...4 {
                s = s.applying(m)
                if i < 4 { XCTAssertFalse(s.isSolved, "\(face.letter)^\(i) unexpectedly solved") }
            }
            XCTAssertTrue(s.isSolved, "\(face.letter)^4 should be solved")
        }
    }

    /// A double turn done twice returns to solved.
    func testDoubleTurnOrderIsTwo() {
        for face in Face.allCases {
            let m = Move(face: face, direction: .double)
            XCTAssertTrue(CubeState.solved.applying(m).applying(m).isSolved)
        }
    }

    /// A move immediately followed by its inverse is a no-op.
    func testMoveThenInverse() {
        for move in Move.allBasic {
            XCTAssertTrue(CubeState.solved.applying(move).applying(move.inverse).isSolved,
                          "\(move.notation) then inverse should be solved")
        }
    }

    /// The "sexy move" R U R' U' has order 6.
    func testSexyMoveOrderIsSix() {
        let sexy = [Move](sequence: "R U R' U'")!
        var s = CubeState.solved
        for i in 1...6 {
            s = s.applying(sexy)
            if i < 6 { XCTAssertFalse(s.isSolved, "sexy^\(i) unexpectedly solved") }
        }
        XCTAssertTrue(s.isSolved, "sexy move applied 6 times should be solved")
    }

    /// The famous result that the sequence `R U` has order 105. This exercises
    /// corner and edge permutation *and* orientation, so a wrong move table
    /// cannot satisfy it by accident.
    func testRUOrderIs105() {
        let ru = [Move](sequence: "R U")!
        var s = CubeState.solved
        var orderFound: Int?
        for i in 1...105 {
            s = s.applying(ru)
            if s.isSolved { orderFound = i; break }
        }
        XCTAssertEqual(orderFound, 105, "order of (R U) should be exactly 105")
    }

    func testRUNotSolvedAtProperDivisors() {
        // 105 = 3 · 5 · 7; none of these proper divisors should return to solved.
        for k in [1, 3, 5, 7, 15, 21, 35] {
            var s = CubeState.solved
            let ru = [Move](sequence: "R U")!
            for _ in 0..<k { s = s.applying(ru) }
            XCTAssertFalse(s.isSolved, "(R U)^\(k) should not be solved")
        }
    }

    /// Superflip: every edge flipped in place, everything else solved. Reid's
    /// canonical 20-move algorithm must produce exactly that state. This pins
    /// the orientation conventions (and chirality) of the move tables.
    func testSuperflipAlgorithmProducesSuperflip() {
        let alg = [Move](sequence: "U R2 F B R B2 R U2 L B2 R U' D' R2 F R' L B2 U2 F2")!
        let s = CubeState.solved.applying(alg)
        let superflip = CubeState(
            cp: Array(0..<8), co: Array(repeating: 0, count: 8),
            ep: Array(0..<12), eo: Array(repeating: 1, count: 12)
        )
        XCTAssertEqual(s, superflip)
        XCTAssertTrue(s.isValid)
        XCTAssertFalse(s.isSolved)
    }

    // MARK: - Scrambling

    func testScrambleThenInverseIsSolved() {
        for seed in UInt64(1)...20 {
            var rng = SeededGenerator(seed: seed)
            let (state, moves) = CubeState.scramble(length: 30, using: &rng)
            XCTAssertEqual(state.applying(moves.inverse), .solved, "seed \(seed): scramble∘inverse ≠ solved")
        }
    }

    func testScrambleIsAlwaysValid() {
        for seed in UInt64(1)...50 {
            var rng = SeededGenerator(seed: seed)
            let (state, _) = CubeState.scramble(length: 25, using: &rng)
            XCTAssertTrue(state.isValid, "seed \(seed): scramble produced an invalid cube")
        }
    }

    func testScrambleNeverRepeatsSameFace() {
        var rng = SeededGenerator(seed: 42)
        let (_, moves) = CubeState.scramble(length: 40, using: &rng)
        for pair in zip(moves, moves.dropFirst()) {
            XCTAssertNotEqual(pair.0.face, pair.1.face, "consecutive moves share a face")
        }
    }

    func testScrambleIsDeterministicForSeed() {
        var a = SeededGenerator(seed: 7)
        var b = SeededGenerator(seed: 7)
        let x = CubeState.scramble(length: 20, using: &a)
        let y = CubeState.scramble(length: 20, using: &b)
        XCTAssertEqual(x.moves, y.moves)
        XCTAssertEqual(x.state, y.state)
    }
}
