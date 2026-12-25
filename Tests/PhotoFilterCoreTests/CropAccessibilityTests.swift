import CoreImage
import XCTest
@testable import PhotoFilterCore

@MainActor
final class CropAccessibilityTests: XCTestCase {
    func testCropAccessibilityText() {
        let image = CIImage(color: .white).cropped(to: CGRect(x: 0, y: 0, width: 1, height: 1))
        let model = PhotoEditorModel(original: image)
        XCTAssertEqual(model.cropAccessibilityText, "크롭 상태, 크롭 없음")
    }
}
