import CoreImage
import XCTest
@testable import PhotoFilterCore

@MainActor
final class ShortestSideCoverageTests: XCTestCase {
    private func makeModel() -> PhotoEditorModel {
        PhotoEditorModel(original: CIImage(color: .red).cropped(to: CGRect(x: 0, y: 0, width: 40, height: 20)))
    }

    func testShortestSideTextAfterRotation() {
        let model = makeModel()
        model.rotate()
        XCTAssertEqual(model.shortestSideText, "짧은 변 20")
    }

    func testShortestSideTextFollowsUndoAndRedo() {
        let model = makeModel()
        model.cropInset(fraction: 0.25)
        model.undo()
        XCTAssertEqual(model.shortestSideText, "짧은 변 20")
        model.redo()
        XCTAssertEqual(model.shortestSideText, "짧은 변 10")
    }

    func testShortestSideTextResets() {
        let model = makeModel()
        model.cropInset(fraction: 0.25)
        model.reset()
        XCTAssertEqual(model.shortestSideText, "짧은 변 20")
    }
}
