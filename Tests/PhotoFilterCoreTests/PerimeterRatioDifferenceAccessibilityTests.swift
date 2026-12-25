import CoreImage
import XCTest
@testable import PhotoFilterCore

@MainActor
final class PerimeterRatioDifferenceAccessibilityTests: XCTestCase {
    func testPerimeterRatioDifferenceAccessibilityText() {
        let image = CIImage(color: .white).cropped(to: CGRect(x: 0, y: 0, width: 3, height: 2))
        let model = PhotoEditorModel(original: image)
        XCTAssertEqual(model.perimeterRatioDifferenceAccessibilityText, "사진 둘레 비율 차이, 둘레 비율 차이 0.10")
    }
}
