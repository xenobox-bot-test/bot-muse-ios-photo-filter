import CoreImage
import XCTest
@testable import PhotoFilterCore

@MainActor
final class LongestSideCoverageTests: XCTestCase {
    private func makeModel() -> PhotoEditorModel {
        PhotoEditorModel(original: CIImage(color: .red).cropped(to: CGRect(x: 0, y: 0, width: 40, height: 20)))
    }

    func testLongestSideTextAfterInsetCrop() {
        let model = makeModel()
        model.cropInset(fraction: 0.25)
        XCTAssertEqual(model.longestSideText, "긴 변 20")
    }

    func testLongestSideTextFollowsUndoAndRedo() {
        let model = makeModel()
        model.cropToCenterSquare()
        model.undo()
        XCTAssertEqual(model.longestSideText, "긴 변 40")
        model.redo()
        XCTAssertEqual(model.longestSideText, "긴 변 20")
    }

    func testLongestSideTextResets() {
        let model = makeModel()
        model.cropToCenterSquare()
        model.reset()
        XCTAssertEqual(model.longestSideText, "긴 변 40")
    }
}
