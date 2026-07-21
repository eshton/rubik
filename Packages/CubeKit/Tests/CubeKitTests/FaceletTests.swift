import XCTest
@testable import CubeKit

final class FaceletTests: XCTestCase {

    func testSolvedFaceletsAreUniformPerFace() {
        let f = CubeState.solved.facelets
        XCTAssertEqual(f.count, 54)
        for face in Face.allCases {
            let block = f[(face.rawValue * 9)..<(face.rawValue * 9 + 9)]
            XCTAssertTrue(block.allSatisfy { $0 == face },
                          "solved \(face.letter) face should be all \(face.letter)")
        }
    }

    func testCentersAreFixed() {
        // Centers must stay put under any scramble.
        var rng = SeededGenerator(seed: 99)
        let (state, _) = CubeState.scramble(length: 30, using: &rng)
        let f = state.facelets
        for face in Face.allCases {
            XCTAssertEqual(f[CubeState.centerIndex(of: face)], face)
        }
    }

    func testSolvedRoundTrips() throws {
        let recovered = try CubeState(facelets: CubeState.solved.facelets)
        XCTAssertEqual(recovered, .solved)
    }

    func testScrambledRoundTrips() throws {
        for seed in UInt64(1)...30 {
            var rng = SeededGenerator(seed: seed)
            let (state, _) = CubeState.scramble(length: 30, using: &rng)
            let recovered = try CubeState(facelets: state.facelets)
            XCTAssertEqual(recovered, state, "seed \(seed): facelet round trip changed the state")
        }
    }

    func testRoundTripAfterHandSequence() throws {
        let state = CubeState.solved.applying(sequence: "R U R' U' F2 L' B D2")
        let recovered = try CubeState(facelets: state.facelets)
        XCTAssertEqual(recovered, state)
    }

    func testWrongCountThrows() {
        XCTAssertThrowsError(try CubeState(facelets: [.U, .R, .F])) { error in
            XCTAssertEqual(error as? CubeState.FaceletError, .wrongCount(3))
        }
    }

    /// A misread scan (an impossible sticker arrangement) must not silently
    /// resolve to a valid cube: either parsing throws, or the parsed state
    /// fails validation. Here we blank an edge sticker to a duplicate color.
    func testCorruptedNetIsCaught() {
        var f = CubeState.solved.facelets
        f[CubeState.edgeFacelet[0][1]] = .U   // UR edge's R sticker misread as U
        if let parsed = try? CubeState(facelets: f) {
            XCTAssertFalse(parsed.isValid, "a corrupted net must not resolve to a valid cube")
        }
        // else: it threw, which is also an acceptable rejection.
    }
}
