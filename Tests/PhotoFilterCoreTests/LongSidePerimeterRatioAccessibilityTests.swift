import CoreImage
import XCTest
@testable import PhotoFilterCore

@MainActor
final class LongSidePerimeterRatioAccessibilityTests: XCTestCase {
    func testLongSidePerimeterRatioAccessibilityText() {
        let image = CIImage(color: .white).cropped(to: CGRect(x: 0, y: 0, width: 3, height: 2))
        let model = PhotoEditorModel(original: image)
        XCTAssertEqual(model.longSidePerimeterRatioAccessibilityText, "사진 긴 변 둘레 비율, 긴 변 대 둘레 0.30:1")
    }
}
