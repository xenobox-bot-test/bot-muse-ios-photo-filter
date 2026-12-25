import CoreImage
import XCTest
@testable import PhotoFilterCore

@MainActor
final class RatioTotalRangeAccessibilityTests: XCTestCase {
    func testRatioTotalRangeAccessibilityText() {
        let image = CIImage(color: .white).cropped(to: CGRect(x: 0, y: 0, width: 3, height: 2))
        let model = PhotoEditorModel(original: image)
        XCTAssertEqual(model.ratioTotalRangeAccessibilityText, "사진 비율 총합 범위, 비율 총합 범위 7.99-25.79")
    }
}
