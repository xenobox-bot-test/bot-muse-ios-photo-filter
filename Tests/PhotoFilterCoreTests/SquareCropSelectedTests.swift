import CoreImage
import XCTest
@testable import PhotoFilterCore

@MainActor
final class SquareCropSelectedTests: XCTestCase {
    func testSquareCropButtonMarksCurrentCrop() {
        let model = PhotoEditorModel(original: CIImage(color: .red).cropped(to: CGRect(x: 0, y: 0, width: 8, height: 4)))
        model.cropToCenterSquare()
        XCTAssertEqual(model.squareCropButtonTitle, "✓ 정사각 크롭 4×4")
        model.clearCrop()
        XCTAssertEqual(model.squareCropButtonTitle, "정사각 크롭 4×4")
    }
}
