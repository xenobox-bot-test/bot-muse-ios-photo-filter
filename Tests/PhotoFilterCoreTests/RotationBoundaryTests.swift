import CoreImage
import XCTest
@testable import PhotoFilterCore

final class RotationBoundaryTests: XCTestCase {
    func testExtremeQuarterTurnsNormalize() {
        XCTAssertEqual(EditState(quarterTurns: Int.max).quarterTurns, 3)
        XCTAssertEqual(EditState(quarterTurns: Int.min).quarterTurns, 0)
        XCTAssertEqual(EditState(quarterTurns: -1).quarterTurns, 3)
    }

    func testDirectQuarterTurnMutationNormalizes() {
        var state = EditState()
        state.quarterTurns = 9
        XCTAssertEqual(state.quarterTurns, 1)
        state.quarterTurns = -2
        XCTAssertEqual(state.quarterTurns, 2)
    }

    func testTransformedImageUsesNormalizedRotation() {
        let image = CIImage(color: .red).cropped(to: CGRect(x: 0, y: 0, width: 40, height: 20))
        let rotated = ImageExporter().transformed(image, state: EditState(quarterTurns: 5))
        XCTAssertEqual(rotated.extent.width, 20, accuracy: 0.001)
        XCTAssertEqual(rotated.extent.height, 40, accuracy: 0.001)
    }
}
