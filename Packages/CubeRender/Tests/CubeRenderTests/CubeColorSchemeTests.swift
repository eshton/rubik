import XCTest
@testable import CubeRender
import CubeKit

final class CubeColorSchemeTests: XCTestCase {

    func testWesternSchemeCoversAllFaces() {
        for face in Face.allCases {
            XCTAssertNotNil(CubeColorScheme.western.colors[face], "\(face.letter) has no color")
        }
    }

    func testWesternColorsAreDistinct() {
        let keys = Face.allCases.map { face -> String in
            let c = CubeColorScheme.western.color(for: face)
            return "\(c.red)-\(c.green)-\(c.blue)"
        }
        XCTAssertEqual(Set(keys).count, 6, "all six face colors should be distinct")
    }

    func testChannelsInUnitRange() {
        for face in Face.allCases {
            let c = CubeColorScheme.western.color(for: face)
            for channel in [c.red, c.green, c.blue] {
                XCTAssertTrue((0.0...1.0).contains(channel), "channel out of range for \(face.letter)")
            }
        }
    }

    func testUnmappedFaceFallsBackToBlack() {
        let empty = CubeColorScheme(colors: [:])
        XCTAssertEqual(empty.color(for: .U), RGBColor(red: 0, green: 0, blue: 0))
    }
}
