import CoreImage
import XCTest
@testable import PhotoFilterCore

@MainActor
final class LongestSideLabelTests: XCTestCase {
    private func makeModel() -> PhotoEditorModel {
        PhotoEditorModel(original: CIImage(color: .red).cropped(to: CGRect(x: 0, y: 0, width: 40, height: 20)))
    }

    func testDefaultLongestSideText() {
        XCTAssertEqual(makeModel().longestSideText, "긴 변 40")
    }

    func testLongestSideTextAfterCenterSquareCrop() {
        let model = makeModel()
        model.cropToCenterSquare()
        XCTAssertEqual(model.longestSideText, "긴 변 20")
    }

    func testLongestSideTextAfterRotation() {
        let model = makeModel()
        model.rotate()
        XCTAssertEqual(model.longestSideText, "긴 변 40")
    }
}
