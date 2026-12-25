import CoreImage
import XCTest
@testable import PhotoFilterCore

@MainActor
final class RatioTotalMidpointAccessibilityTests: XCTestCase {
    func testRatioTotalMidpointAccessibilityText() {
        let image = CIImage(color: .white).cropped(to: CGRect(x: 0, y: 0, width: 3, height: 2))
        let model = PhotoEditorModel(original: image)
        XCTAssertEqual(model.ratioTotalMidpointAccessibilityText, "사진 비율 총합 중간값, 비율 총합 중간값 16.89")
    }
}
