import CoreImage
import XCTest
@testable import PhotoFilterCore

@MainActor
final class MegapixelAccessibilityTests: XCTestCase {
    func testMegapixelAccessibilityText() {
        let image = CIImage(color: .white).cropped(to: CGRect(x: 0, y: 0, width: 1000, height: 1000))
        let model = PhotoEditorModel(original: image)
        XCTAssertEqual(model.megapixelAccessibilityText, "메가픽셀, 1.00MP")
    }
}
