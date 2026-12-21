import CoreImage
import XCTest
@testable import PhotoFilterCore

@MainActor
final class MegapixelCoverageTests: XCTestCase {
    private func makeModel() -> PhotoEditorModel {
        PhotoEditorModel(original: CIImage(color: .red).cropped(to: CGRect(x: 0, y: 0, width: 2000, height: 1000)))
    }

    func testMegapixelTextAfterInsetCrop() {
        let model = makeModel()
        model.cropInset(fraction: 0.25)
        XCTAssertEqual(model.megapixelText, "0.50MP")
    }

    func testMegapixelTextFollowsUndoAndRedo() {
        let model = makeModel()
        model.cropToCenterSquare()
        model.undo()
        XCTAssertEqual(model.megapixelText, "2.00MP")
        model.redo()
        XCTAssertEqual(model.megapixelText, "1.00MP")
    }

    func testMegapixelTextResets() {
        let model = makeModel()
        model.cropToCenterSquare()
        model.reset()
        XCTAssertEqual(model.megapixelText, "2.00MP")
    }
}
