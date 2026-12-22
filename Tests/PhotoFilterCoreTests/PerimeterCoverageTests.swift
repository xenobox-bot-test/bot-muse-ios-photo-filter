import CoreImage
import XCTest
@testable import PhotoFilterCore

@MainActor
final class PerimeterCoverageTests: XCTestCase {
    private func makeModel() -> PhotoEditorModel {
        PhotoEditorModel(original: CIImage(color: .red).cropped(to: CGRect(x: 0, y: 0, width: 40, height: 20)))
    }

    func testPerimeterTextAfterInsetCrop() {
        let model = makeModel()
        model.cropInset(fraction: 0.25)
        XCTAssertEqual(model.perimeterText, "둘레 60")
    }

    func testPerimeterTextFollowsUndoAndRedo() {
        let model = makeModel()
        model.cropInset(fraction: 0.25)
        model.undo()
        XCTAssertEqual(model.perimeterText, "둘레 120")
        model.redo()
        XCTAssertEqual(model.perimeterText, "둘레 60")
    }

    func testPerimeterTextResets() {
        let model = makeModel()
        model.cropInset(fraction: 0.25)
        model.reset()
        XCTAssertEqual(model.perimeterText, "둘레 120")
    }
}
