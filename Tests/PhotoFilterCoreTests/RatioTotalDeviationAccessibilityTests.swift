import CoreImage
import XCTest
@testable import PhotoFilterCore

@MainActor
final class RatioTotalDeviationAccessibilityTests: XCTestCase {
    func testRatioTotalDeviationAccessibilityText() {
        let image = CIImage(color: .white).cropped(to: CGRect(x: 0, y: 0, width: 3, height: 2))
        let model = PhotoEditorModel(original: image)
        XCTAssertEqual(model.ratioTotalDeviationAccessibilityText, "사진 비율 총합 표준편차, 비율 총합 표준편차 8.90")
    }
}
