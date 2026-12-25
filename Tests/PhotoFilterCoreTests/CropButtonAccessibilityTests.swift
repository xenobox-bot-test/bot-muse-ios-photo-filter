import CoreImage
import XCTest
@testable import PhotoFilterCore

@MainActor
final class CropButtonAccessibilityTests: XCTestCase {
    func testCropAccessibilityTextTracksCrop() {
        let image = CIImage(color: .white).cropped(to: CGRect(x: 0, y: 0, width: 16, height: 9))
        let model = PhotoEditorModel(original: image)
        XCTAssertFalse(model.cropAccessibilityText.isEmpty)
        _ = model.cropToAspectRatio(width: 4, height: 3)
        XCTAssertTrue(model.cropAccessibilityText.contains("크롭"))
    }
}
