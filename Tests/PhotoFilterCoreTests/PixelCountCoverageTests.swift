import CoreImage
import XCTest
@testable import PhotoFilterCore

@MainActor
final class PixelCountCoverageTests: XCTestCase {
    private func makeModel() -> PhotoEditorModel {
        PhotoEditorModel(original: CIImage(color: .red).cropped(to: CGRect(x: 0, y: 0, width: 40, height: 20)))
    }

    func testPixelCountTextAfterInsetCrop() {
        let model = makeModel()
        model.cropInset(fraction: 0.25)
        XCTAssertEqual(model.pixelCountText, "200 픽셀")
    }

    func testPixelCountTextFollowsUndoAndRedo() {
        let model = makeModel()
        model.cropToCenterSquare()
        model.undo()
        XCTAssertEqual(model.pixelCountText, "800 픽셀")
        model.redo()
        XCTAssertEqual(model.pixelCountText, "400 픽셀")
    }

    func testPixelCountTextResets() {
        let model = makeModel()
        model.cropToCenterSquare()
        model.reset()
        XCTAssertEqual(model.pixelCountText, "800 픽셀")
    }
}
