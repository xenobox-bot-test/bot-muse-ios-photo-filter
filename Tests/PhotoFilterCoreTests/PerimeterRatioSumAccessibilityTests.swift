import CoreImage
import XCTest
@testable import PhotoFilterCore

@MainActor
final class PerimeterRatioSumAccessibilityTests: XCTestCase {
    func testPerimeterRatioSumAccessibilityText() {
        let image = CIImage(color: .white).cropped(to: CGRect(x: 0, y: 0, width: 3, height: 2))
        let model = PhotoEditorModel(original: image)
        XCTAssertEqual(model.perimeterRatioSumAccessibilityText, "사진 둘레 비율 합, 둘레 비율 합 11.11")
    }
}
