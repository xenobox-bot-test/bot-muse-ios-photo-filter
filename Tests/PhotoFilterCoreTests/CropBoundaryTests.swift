import CoreImage
import XCTest
@testable import PhotoFilterCore

@MainActor
final class CropBoundaryTests: XCTestCase {
    private func editor() -> PhotoEditorModel {
        PhotoEditorModel(original: CIImage(color: .red).cropped(to: CGRect(x: 0, y: 0, width: 40, height: 20)))
    }

    func testCenterSquareReportsRect() {
        XCTAssertEqual(editor().cropToCenterSquare(), CGRect(x: 10, y: 0, width: 20, height: 20))
    }

    func testInsetReportsRect() {
        XCTAssertEqual(editor().cropInset(fraction: 0.25), CGRect(x: 10, y: 5, width: 20, height: 10))
    }

    func testClearCropReportsResult() {
        let editor = editor()
        XCTAssertFalse(editor.clearCrop())
        editor.cropToCenterSquare()
        XCTAssertTrue(editor.clearCrop())
    }
}
