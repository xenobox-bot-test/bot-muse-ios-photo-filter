import CoreImage
import XCTest
@testable import PhotoFilterCore

@MainActor
final class EditorDimensionLabelTests: XCTestCase {
    func testDimensionTextMatchesOriginalSize() {
        let model = PhotoEditorModel(original: CIImage(color: .red).cropped(to: CGRect(x: 0, y: 0, width: 120, height: 80)))
        XCTAssertEqual(model.editedDimensionText, "120 x 80")
    }

    func testDimensionTextSwapsAfterRotation() {
        let model = PhotoEditorModel(original: CIImage(color: .red).cropped(to: CGRect(x: 0, y: 0, width: 120, height: 80)))
        model.rotate()
        XCTAssertEqual(model.editedDimensionText, "80 x 120")
    }

    func testDimensionTextShrinksAfterCenterSquareCrop() {
        let model = PhotoEditorModel(original: CIImage(color: .red).cropped(to: CGRect(x: 0, y: 0, width: 120, height: 80)))
        model.cropToCenterSquare()
        XCTAssertEqual(model.editedDimensionText, "80 x 80")
    }
}
