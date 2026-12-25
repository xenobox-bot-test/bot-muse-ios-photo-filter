import CoreImage
import XCTest
@testable import PhotoFilterCore

@MainActor
final class RatioTotalQuadraticMeanAccessibilityTests: XCTestCase {
    func testRatioTotalQuadraticMeanAccessibilityText() {
        let image = CIImage(color: .white).cropped(to: CGRect(x: 0, y: 0, width: 3, height: 2))
        let model = PhotoEditorModel(original: image)
        XCTAssertEqual(model.ratioTotalQuadraticMeanAccessibilityText, "사진 비율 총합 이차 평균, 비율 총합 이차 평균 19.09")
    }
}
