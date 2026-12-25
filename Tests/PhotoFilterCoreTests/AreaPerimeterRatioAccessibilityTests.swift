import CoreImage
import XCTest
@testable import PhotoFilterCore

@MainActor
final class AreaPerimeterRatioAccessibilityTests: XCTestCase {
    func testAreaPerimeterRatioAccessibilityText() {
        let image = CIImage(color: .white).cropped(to: CGRect(x: 0, y: 0, width: 3, height: 2))
        let model = PhotoEditorModel(original: image)
        XCTAssertEqual(model.areaPerimeterRatioAccessibilityText, "사진 넓이 둘레 비율, 넓이 대 둘레 0.60:1")
    }
}
