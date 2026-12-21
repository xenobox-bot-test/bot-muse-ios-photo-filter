import CoreImage
import XCTest
@testable import PhotoFilterCore

@MainActor
final class CropStatusCoverageTests: XCTestCase {
    private func makeModel() -> PhotoEditorModel {
        PhotoEditorModel(original: CIImage(color: .red).cropped(to: CGRect(x: 0, y: 0, width: 40, height: 20)))
    }

    func testCropStatusTextAfterInsetCrop() {
        let model = makeModel()
        model.cropInset(fraction: 0.1)
        XCTAssertEqual(model.cropStatusText, "크롭 적용")
    }

    func testCropStatusTextFollowsUndoAndRedo() {
        let model = makeModel()
        model.cropToCenterSquare()
        model.undo()
        XCTAssertEqual(model.cropStatusText, "크롭 없음")
        model.redo()
        XCTAssertEqual(model.cropStatusText, "크롭 적용")
    }

    func testCropStatusTextResets() {
        let model = makeModel()
        model.cropToCenterSquare()
        model.reset()
        XCTAssertEqual(model.cropStatusText, "크롭 없음")
    }
}
