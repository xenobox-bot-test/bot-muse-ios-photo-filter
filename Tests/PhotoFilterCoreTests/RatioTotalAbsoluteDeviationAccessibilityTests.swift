import CoreImage
import XCTest
@testable import PhotoFilterCore

@MainActor
final class RatioTotalAbsoluteDeviationAccessibilityTests: XCTestCase {
    func testRatioTotalAbsoluteDeviationAccessibilityText() {
        let image = CIImage(color: .white).cropped(to: CGRect(x: 0, y: 0, width: 3, height: 2))
        let model = PhotoEditorModel(original: image)
        XCTAssertEqual(model.ratioTotalAbsoluteDeviationAccessibilityText, "사진 비율 총합 평균 절대 편차, 비율 총합 평균 절대 편차 8.90")
    }
}
