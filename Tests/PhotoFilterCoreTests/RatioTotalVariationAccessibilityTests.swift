import CoreImage
import XCTest
@testable import PhotoFilterCore

@MainActor
final class RatioTotalVariationAccessibilityTests: XCTestCase {
    func testRatioTotalVariationAccessibilityText() {
        let image = CIImage(color: .white).cropped(to: CGRect(x: 0, y: 0, width: 3, height: 2))
        let model = PhotoEditorModel(original: image)
        XCTAssertEqual(model.ratioTotalVariationAccessibilityText, "사진 비율 총합 변동 계수, 비율 총합 변동 계수 52.7%")
    }
}
