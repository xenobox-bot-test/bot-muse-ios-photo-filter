import CoreImage
import XCTest
@testable import PhotoFilterCore

@MainActor
final class EditorCropControlsTests: XCTestCase {
    private func makeModel() -> PhotoEditorModel {
        PhotoEditorModel(original: CIImage(color: .blue).cropped(to: CGRect(x: 10, y: 20, width: 8, height: 4)))
    }

    func testCenterSquareCropAndUndo() {
        let model = makeModel()
        model.cropToCenterSquare()
        XCTAssertEqual(model.cropRect, CGRect(x: 12, y: 20, width: 4, height: 4))
        XCTAssertEqual(model.edited.extent.width, 4, accuracy: 0.001)
        model.undo()
        XCTAssertNil(model.cropRect)
    }

    func testInsetCropClampsFraction() {
        let model = makeModel()
        model.cropInset(fraction: 1)
        XCTAssertEqual(model.cropRect?.width ?? 0, 0.8, accuracy: 0.001)
        XCTAssertEqual(model.cropRect?.height ?? 0, 0.4, accuracy: 0.001)
    }

    func testResetClearsCrop() {
        let model = makeModel()
        model.cropInset(fraction: 0.1)
        model.reset()
        XCTAssertNil(model.cropRect)
        model.undo()
        XCTAssertNotNil(model.cropRect)
    }
}
