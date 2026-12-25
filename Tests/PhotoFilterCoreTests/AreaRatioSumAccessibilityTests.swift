import CoreImage
import XCTest
@testable import PhotoFilterCore

@MainActor
final class AreaRatioSumAccessibilityTests: XCTestCase {
    func testAreaRatioSumAccessibilityText() {
        let image = CIImage(color: .white).cropped(to: CGRect(x: 0, y: 0, width: 3, height: 2))
        let model = PhotoEditorModel(original: image)
        XCTAssertEqual(model.areaRatioSumAccessibilityText, "사진 넓이 비율 합, 넓이 비율 합 7.26")
    }
}
