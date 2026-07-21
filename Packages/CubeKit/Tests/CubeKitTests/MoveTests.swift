import XCTest
@testable import CubeKit

final class MoveTests: XCTestCase {

    func testNotationRoundTrip() {
        for move in Move.allBasic {
            XCTAssertEqual(Move(notation: move.notation), move, "round trip failed for \(move.notation)")
        }
    }

    func testParseModifiers() {
        XCTAssertEqual(Move(notation: "R"), Move(face: .R, direction: .clockwise))
        XCTAssertEqual(Move(notation: "R'"), Move(face: .R, direction: .counterClockwise))
        XCTAssertEqual(Move(notation: "R2"), Move(face: .R, direction: .double))
        XCTAssertEqual(Move(notation: "U’"), Move(face: .U, direction: .counterClockwise)) // curly prime
    }

    func testParseRejectsGarbage() {
        XCTAssertNil(Move(notation: ""))
        XCTAssertNil(Move(notation: "X"))       // not a face
        XCTAssertNil(Move(notation: "R3"))      // no such modifier
        XCTAssertNil(Move(notation: "RR"))
        XCTAssertNil(Move(notation: "r"))       // wide moves not in Phase 0
    }

    func testInverse() {
        XCTAssertEqual(Move(notation: "R")!.inverse, Move(notation: "R'"))
        XCTAssertEqual(Move(notation: "R'")!.inverse, Move(notation: "R"))
        XCTAssertEqual(Move(notation: "R2")!.inverse, Move(notation: "R2"))
    }

    func testSequenceParsing() {
        let moves = [Move](sequence: "R U R' U'")
        XCTAssertEqual(moves?.count, 4)
        XCTAssertEqual(moves?.notation, "R U R' U'")
        XCTAssertNil([Move](sequence: "R U X"))   // one bad token fails the whole parse
    }

    func testSequenceInverse() {
        let moves = [Move](sequence: "R U F'")!
        XCTAssertEqual(moves.inverse.notation, "F U' R'")
    }
}
