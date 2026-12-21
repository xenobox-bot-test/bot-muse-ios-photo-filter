import CoreImage
import XCTest
@testable import PhotoFilterCore

@MainActor
final class AspectRatioCoverageTests: XCTestCase {
    private func makeModel() -> PhotoEditorModel {
        PhotoEditorModel(original: CIImage(color: .red).cropped(to: CGRect(x: 0, y: 0, width: 40, height: 20)))
    }

    func testAspectRatioTextAfterInsetCrop() {
        let model = makeModel()
        model.cropInset(fraction: 0.25)
        XCTAssertEqual(model.aspectRatioText, "비율 2.00:1")
    }

    func testAspectRatioTextFollowsUndoAndRedo() {
        let model = makeModel()
        model.rotate()
        model.undo()
        XCTAssertEqual(model.aspectRatioText, "비율 2.00:1")
        model.redo()
        XCTAssertEqual(model.aspectRatioText, "비율 0.50:1")
    }

    func testAspectRatioTextResets() {
        let model = makeModel()
        model.cropToCenterSquare()
        model.reset()
        XCTAssertEqual(model.aspectRatioText, "비율 2.00:1")
    }
}
