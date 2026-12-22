import CoreImage
import XCTest
@testable import PhotoFilterCore

@MainActor
final class HalfPerimeterCoverageTests: XCTestCase {
    private func makeModel() -> PhotoEditorModel {
        PhotoEditorModel(original: CIImage(color: .red).cropped(to: CGRect(x: 0, y: 0, width: 40, height: 20)))
    }

    func testHalfPerimeterTextAfterInsetCrop() {
        let model = makeModel()
        model.cropInset(fraction: 0.25)
        XCTAssertEqual(model.halfPerimeterText, "반둘레 30")
    }

    func testHalfPerimeterTextAfterUndoAndRedo() {
        let model = makeModel()
        model.cropToCenterSquare()
        model.undo()
        XCTAssertEqual(model.halfPerimeterText, "반둘레 60")
        model.redo()
        XCTAssertEqual(model.halfPerimeterText, "반둘레 40")
    }

    func testHalfPerimeterTextAfterReset() {
        let model = makeModel()
        model.cropToCenterSquare()
        model.reset()
        XCTAssertEqual(model.halfPerimeterText, "반둘레 60")
    }
}
