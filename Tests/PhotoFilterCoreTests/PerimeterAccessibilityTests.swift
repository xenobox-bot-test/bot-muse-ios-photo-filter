import CoreImage
import XCTest
@testable import PhotoFilterCore

@MainActor
final class PerimeterAccessibilityTests: XCTestCase {
    func testPerimeterAccessibilityText() {
        let image = CIImage(color: .white).cropped(to: CGRect(x: 0, y: 0, width: 3, height: 2))
        let model = PhotoEditorModel(original: image)
        XCTAssertEqual(model.perimeterAccessibilityText, "사진 둘레, 둘레 10")
    }
}
