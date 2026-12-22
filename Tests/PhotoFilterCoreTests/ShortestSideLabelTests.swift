import CoreImage
import XCTest
@testable import PhotoFilterCore

@MainActor
final class ShortestSideLabelTests: XCTestCase {
    private func makeModel() -> PhotoEditorModel {
        PhotoEditorModel(original: CIImage(color: .red).cropped(to: CGRect(x: 0, y: 0, width: 40, height: 20)))
    }

    func testDefaultShortestSideText() {
        XCTAssertEqual(makeModel().shortestSideText, "짧은 변 20")
    }

    func testShortestSideTextAfterCenterSquareCrop() {
        let model = makeModel()
        model.cropToCenterSquare()
        XCTAssertEqual(model.shortestSideText, "짧은 변 20")
    }

    func testShortestSideTextAfterInsetCrop() {
        let model = makeModel()
        model.cropInset(fraction: 0.25)
        XCTAssertEqual(model.shortestSideText, "짧은 변 10")
    }
}
