import CoreImage
import XCTest
@testable import PhotoFilterCore

@MainActor
final class JPEGQualityAccessibilityTests: XCTestCase {
    func testJPEGQualityAccessibilityText() {
        let image = CIImage(color: .white).cropped(to: CGRect(x: 0, y: 0, width: 1, height: 1))
        let model = PhotoEditorModel(original: image)
        XCTAssertEqual(model.jpegQualityAccessibilityText, "JPEG 품질, 90%")
    }
}
