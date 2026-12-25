import CoreImage
import XCTest
@testable import PhotoFilterCore

@MainActor
final class HalfPerimeterAccessibilityTests: XCTestCase {
    func testHalfPerimeterAccessibilityText() {
        let image = CIImage(color: .white).cropped(to: CGRect(x: 0, y: 0, width: 3, height: 2))
        let model = PhotoEditorModel(original: image)
        XCTAssertEqual(model.halfPerimeterAccessibilityText, "사진 반둘레, 반둘레 5")
    }
}
