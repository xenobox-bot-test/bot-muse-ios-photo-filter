import CoreImage
import XCTest
@testable import PhotoFilterCore

@MainActor
final class RatioSumTotalAccessibilityTests: XCTestCase {
    func testRatioSumTotalAccessibilityText() {
        let image = CIImage(color: .white).cropped(to: CGRect(x: 0, y: 0, width: 3, height: 2))
        let model = PhotoEditorModel(original: image)
        XCTAssertEqual(model.ratioSumTotalAccessibilityText, "사진 비율 합 총합, 비율 합 총합 25.79")
    }
}
