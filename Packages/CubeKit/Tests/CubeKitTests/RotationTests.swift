import XCTest
@testable import CubeKit

final class RotationTests: XCTestCase {

    // MARK: - Rotations reorient without disturbing pieces

    func testRotationLeavesPiecesSolved() {
        for axis in Rotation.Axis.allCases {
            let r = Rotation(axis: axis, direction: .clockwise)
            let s = CubeState.solved.applying(r)
            XCTAssertTrue(s.isSolved, "\(axis.rawValue) should leave the pieces solved")
            XCTAssertTrue(s.isValid)
            XCTAssertFalse(s.isHomeOriented, "\(axis.rawValue) should change the grip")
        }
    }

    func testRotationOrderIsFour() {
        for axis in Rotation.Axis.allCases {
            let r = Rotation(axis: axis, direction: .clockwise)
            var s = CubeState.solved
            for i in 1...4 {
                s = s.applying(r)
                if i < 4 { XCTAssertFalse(s.isHomeOriented, "\(axis.rawValue)^\(i) already home") }
            }
            XCTAssertEqual(s, .solved, "\(axis.rawValue)^4 should be the identity grip")
            XCTAssertTrue(s.isHomeOriented)
        }
    }

    func testRotationInverseRestoresGrip() {
        for axis in Rotation.Axis.allCases {
            let r = Rotation(axis: axis, direction: .clockwise)
            XCTAssertEqual(CubeState.solved.applying(r).applying(r.inverse), .solved)
        }
    }

    // MARK: - Conjugation identities pin the orientation math

    /// After a `y`, the right-hand face is what used to be the back, so a turn
    /// of the (logical) right face equals a fixed `B`.
    func testConjugationYRotatesRIntoB() {
        let conjugated = CubeState.solved.applying(turnSequence: "y R y'")
        let direct = CubeState.solved.applying(sequence: "B")
        XCTAssertEqual(conjugated, direct)
    }

    /// `x` lifts the front to the top: a logical `U` after `x` equals `F`.
    func testConjugationXRotatesUIntoF() {
        let conjugated = CubeState.solved.applying(turnSequence: "x U x'")
        let direct = CubeState.solved.applying(sequence: "F")
        XCTAssertEqual(conjugated, direct)
    }

    /// `z` brings the left to the top: a logical `U` after `z` equals `L`.
    func testConjugationZRotatesUIntoL() {
        let conjugated = CubeState.solved.applying(turnSequence: "z U z'")
        let direct = CubeState.solved.applying(sequence: "L")
        XCTAssertEqual(conjugated, direct)
    }

    /// A rotation followed by its inverse around a scrambled cube is a no-op.
    func testRotationRoundTripOnScramble() {
        var rng = SeededGenerator(seed: 5)
        let (state, _) = CubeState.scramble(length: 25, using: &rng)
        XCTAssertEqual(state.applying(Rotation(axis: .y, direction: .clockwise))
                            .applying(Rotation(axis: .y, direction: .counterClockwise)),
                       state)
    }

    // MARK: - Notation

    func testRotationNotationRoundTrip() {
        for axis in Rotation.Axis.allCases {
            for dir in [Move.Direction.clockwise, .counterClockwise, .double] {
                let r = Rotation(axis: axis, direction: dir)
                XCTAssertEqual(Rotation(notation: r.notation), r)
            }
        }
    }

    func testTurnSequenceParsing() {
        let turns = [Turn](turnSequence: "y R U R' y'")
        XCTAssertEqual(turns?.count, 5)
        XCTAssertEqual(turns?.notation, "y R U R' y'")
        XCTAssertNil([Turn](turnSequence: "y R Q"))   // bad token
    }

    func testTurnInverse() {
        let turns = [Turn](turnSequence: "y R U'")!
        XCTAssertEqual(turns.inverse.notation, "U R' y'")
    }

    func testTurnSequenceInverseSolves() {
        var rng = SeededGenerator(seed: 11)
        let (state, _) = CubeState.scramble(length: 20, using: &rng)
        let turns = [Turn](turnSequence: "y R U R' U' y' x F z2 D")!
        XCTAssertEqual(state.applying(turns).applying(turns.inverse), state)
    }
}
