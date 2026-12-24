import CoreImage
import XCTest
@testable import PhotoFilterCore

@MainActor
final class CropResultBoundaryTests: XCTestCase {
    private func editor() -> PhotoEditorModel {
        PhotoEditorModel(original: CIImage(color: .red).cropped(to: CGRect(x: 0, y: 0, width: 40, height: 20)))
    }

    func testCropToSquare() {
        let rect = editor().cropToAspectRatio(width: 1, height: 1)
        XCTAssertEqual(rect.width, 20)
        XCTAssertEqual(rect.height, 20)
    }

    func testCropToWide() {
        let rect = editor().cropToAspectRatio(width: 2, height: 1)
        XCTAssertEqual(rect.width, 40)
        XCTAssertEqual(rect.height, 20)
    }

    func testCropInvalidRatio() {
        let rect = editor().cropToAspectRatio(width: .nan, height: 1)
        XCTAssertEqual(rect.width, 20)
    }
}
