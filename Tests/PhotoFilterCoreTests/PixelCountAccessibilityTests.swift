import CoreImage
import XCTest
@testable import PhotoFilterCore

@MainActor
final class PixelCountAccessibilityTests: XCTestCase {
    func testPixelCountAccessibilityText() {
        let image = CIImage(color: .white).cropped(to: CGRect(x: 0, y: 0, width: 2, height: 3))
        let model = PhotoEditorModel(original: image)
        XCTAssertEqual(model.pixelCountAccessibilityText, "픽셀 수, 6 픽셀")
    }
}
