import CoreImage
import XCTest
@testable import PhotoFilterCore

@MainActor
final class EditorCropCoverageTests: XCTestCase {
    private func makeModel() -> PhotoEditorModel {
        PhotoEditorModel(original: CIImage(color: .orange).cropped(to: CGRect(x: 0, y: 0, width: 10, height: 6)))
    }

    func testClearCropWhenNoneDoesNotAddUndoStep() {
        let model = makeModel()
        model.clearCrop()
        XCTAssertFalse(model.canUndo)
    }

    func testZeroInsetCropKeepsFullExtent() {
        let model = makeModel()
        model.cropInset(fraction: 0)
        XCTAssertEqual(model.cropRect, CGRect(x: 0, y: 0, width: 10, height: 6))
    }

    func testCropThenRotateExports() {
        let model = makeModel()
        model.cropToCenterSquare()
        model.rotate()
        XCTAssertEqual(model.edited.extent.width, 6, accuracy: 0.001)
        XCTAssertEqual(model.edited.extent.height, 6, accuracy: 0.001)
        XCTAssertFalse(model.export(format: .png)?.isEmpty ?? true)
    }
}
