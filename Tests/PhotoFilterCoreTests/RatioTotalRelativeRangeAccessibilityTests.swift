import CoreImage
import XCTest
@testable import PhotoFilterCore

@MainActor
final class RatioTotalRelativeRangeAccessibilityTests: XCTestCase {
    func testRatioTotalRelativeRangeAccessibilityText() {
        let image = CIImage(color: .white).cropped(to: CGRect(x: 0, y: 0, width: 3, height: 2))
        let model = PhotoEditorModel(original: image)
        XCTAssertEqual(model.ratioTotalRelativeRangeAccessibilityText, "사진 비율 총합 상대 범위, 비율 총합 상대 범위 105.4%")
    }
}
