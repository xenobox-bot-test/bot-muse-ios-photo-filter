import CoreImage
import XCTest
@testable import PhotoFilterCore

@MainActor
final class RatioAverageTotalAccessibilityTests: XCTestCase {
    func testRatioAverageTotalAccessibilityText() {
        let image = CIImage(color: .white).cropped(to: CGRect(x: 0, y: 0, width: 3, height: 2))
        let model = PhotoEditorModel(original: image)
        XCTAssertEqual(model.ratioAverageTotalAccessibilityText, "사진 비율 평균 총합, 비율 평균 총합 7.99")
    }
}
