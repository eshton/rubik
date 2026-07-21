import XCTest
@testable import CubeRender
import CubeKit

final class CubeGeometryTests: XCTestCase {

    func testSlotCountAndCoordinates() {
        XCTAssertEqual(CubeGeometry.slots.count, 26)
        XCTAssertFalse(CubeGeometry.slots.contains(CubeGeometry.Slot(0, 0, 0)),
                       "the hidden core should not be a slot")
        for s in CubeGeometry.slots {
            XCTAssertTrue([-1, 0, 1].contains(s.x))
            XCTAssertTrue([-1, 0, 1].contains(s.y))
            XCTAssertTrue([-1, 0, 1].contains(s.z))
        }
        XCTAssertEqual(Set(CubeGeometry.slots).count, 26, "slots must be unique")
    }

    func testEveryFaceletMapsToAValidSlot() {
        let slotSet = Set(CubeGeometry.slots)
        for i in 0..<54 {
            XCTAssertTrue(slotSet.contains(CubeGeometry.slot(forFacelet: i)),
                          "facelet \(i) mapped outside the cube")
        }
    }

    /// The 54 facelets partition across the 26 slots with exactly as many
    /// stickers per slot as that slot has exposed faces (corner 3, edge 2,
    /// center 1). This pins the whole facelet→slot map as a valid covering.
    func testFaceletsCoverSlotsByExposedFaceCount() {
        var counts: [CubeGeometry.Slot: Int] = [:]
        for i in 0..<54 {
            counts[CubeGeometry.slot(forFacelet: i), default: 0] += 1
        }
        XCTAssertEqual(counts.count, 26, "every slot should receive at least one sticker")
        for (slot, count) in counts {
            XCTAssertEqual(count, slot.nonZeroAxisCount,
                           "slot \(slot) got \(count) stickers, expected \(slot.nonZeroAxisCount)")
        }
        XCTAssertEqual(counts.values.reduce(0, +), 54)
    }

    func testLayerSizes() {
        for face in Face.allCases {
            XCTAssertEqual(CubeGeometry.slots(in: face).count, 9,
                           "\(face.letter) layer should contain 9 cubies")
        }
    }

    func testLayerMembershipFixesOneCoordinate() {
        for face in Face.allCases {
            for slot in CubeGeometry.slots(in: face) {
                switch face {
                case .U: XCTAssertEqual(slot.y, 1)
                case .D: XCTAssertEqual(slot.y, -1)
                case .R: XCTAssertEqual(slot.x, 1)
                case .L: XCTAssertEqual(slot.x, -1)
                case .F: XCTAssertEqual(slot.z, 1)
                case .B: XCTAssertEqual(slot.z, -1)
                }
            }
        }
    }

    // MARK: - Consistency with CubeKit's cubie tables

    func testCornerFaceletsShareOneCornerSlot() {
        for corner in CubeState.cornerFacelet {
            let slots = corner.map { CubeGeometry.slot(forFacelet: $0) }
            XCTAssertEqual(Set(slots).count, 1,
                           "corner facelets \(corner) should map to a single slot")
            XCTAssertEqual(slots[0].nonZeroAxisCount, 3, "a corner slot has 3 exposed faces")
        }
    }

    func testEdgeFaceletsShareOneEdgeSlot() {
        for edge in CubeState.edgeFacelet {
            let slots = edge.map { CubeGeometry.slot(forFacelet: $0) }
            XCTAssertEqual(Set(slots).count, 1,
                           "edge facelets \(edge) should map to a single slot")
            XCTAssertEqual(slots[0].nonZeroAxisCount, 2, "an edge slot has 2 exposed faces")
        }
    }

    func testCentersMapToFaceCenterSlots() {
        for face in Face.allCases {
            let slot = CubeGeometry.slot(forFacelet: CubeState.centerIndex(of: face))
            XCTAssertEqual(slot.nonZeroAxisCount, 1, "a center slot has 1 exposed face")
            XCTAssertTrue(CubeGeometry.slots(in: face).contains(slot),
                          "\(face.letter) center should sit in the \(face.letter) layer")
        }
    }

    func testMaterialIndicesAreADistinctPermutation() {
        let indices = Face.allCases.map { CubeGeometry.materialIndex(forNormal: $0) }
        XCTAssertEqual(Set(indices), Set(0..<6), "each face maps to a distinct SCNBox material slot")
    }
}
