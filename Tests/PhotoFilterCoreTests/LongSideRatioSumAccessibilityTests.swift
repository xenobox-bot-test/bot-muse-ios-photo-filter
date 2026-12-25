import CoreImage
import XCTest
@testable import PhotoFilterCore

@MainActor
final class LongSideRatioSumAccessibilityTests: XCTestCase {
    func testLongSideRatioSumAccessibilityText() {
        let image = CIImage(color: .white).cropped(to: CGRect(x: 0, y: 0, width: 3, height: 2))
        let model = PhotoEditorModel(original: image)
        XCTAssertEqual(model.longSideRatioSumAccessibilityText, "사진 긴 변 비율 합, 긴 변 비율 합 2.63")
    }
}
