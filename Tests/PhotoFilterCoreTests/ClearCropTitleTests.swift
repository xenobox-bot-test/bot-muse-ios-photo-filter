import CoreImage
import XCTest
@testable import PhotoFilterCore

@MainActor
final class ClearCropTitleTests: XCTestCase {
    func testClearCropButtonShowsCropSize() {
        let model = PhotoEditorModel(original: CIImage(color: .red).cropped(to: CGRect(x: 0, y: 0, width: 8, height: 4)))
        XCTAssertEqual(model.clearCropButtonTitle, "크롭 해제")
        model.cropToCenterSquare()
        XCTAssertEqual(model.clearCropButtonTitle, "크롭 해제 4×4")
    }
}
