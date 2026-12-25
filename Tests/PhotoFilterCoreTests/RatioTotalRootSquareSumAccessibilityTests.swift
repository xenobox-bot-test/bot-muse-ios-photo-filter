import CoreImage
import XCTest
@testable import PhotoFilterCore

@MainActor
final class RatioTotalRootSquareSumAccessibilityTests: XCTestCase {
    func testRatioTotalRootSquareSumAccessibilityText() {
        let image = CIImage(color: .white).cropped(to: CGRect(x: 0, y: 0, width: 3, height: 2))
        let model = PhotoEditorModel(original: image)
        XCTAssertEqual(model.ratioTotalRootSquareSumAccessibilityText, "사진 비율 총합 제곱근 제곱합, 비율 총합 제곱근 제곱합 27.00")
    }
}
