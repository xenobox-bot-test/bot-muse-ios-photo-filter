import CoreImage
import XCTest
@testable import PhotoFilterCore

@MainActor
final class RatioTotalVarianceAccessibilityTests: XCTestCase {
    func testRatioTotalVarianceAccessibilityText() {
        let image = CIImage(color: .white).cropped(to: CGRect(x: 0, y: 0, width: 3, height: 2))
        let model = PhotoEditorModel(original: image)
        XCTAssertEqual(model.ratioTotalVarianceAccessibilityText, "사진 비율 총합 분산, 비율 총합 분산 79.21")
    }
}
