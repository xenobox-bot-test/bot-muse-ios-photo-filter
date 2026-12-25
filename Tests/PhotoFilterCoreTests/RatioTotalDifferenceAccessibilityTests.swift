import CoreImage
import XCTest
@testable import PhotoFilterCore

@MainActor
final class RatioTotalDifferenceAccessibilityTests: XCTestCase {
    func testRatioTotalDifferenceAccessibilityText() {
        let image = CIImage(color: .white).cropped(to: CGRect(x: 0, y: 0, width: 3, height: 2))
        let model = PhotoEditorModel(original: image)
        XCTAssertEqual(model.ratioTotalDifferenceAccessibilityText, "사진 비율 총합 차이, 비율 총합 차이 17.80")
    }
}
