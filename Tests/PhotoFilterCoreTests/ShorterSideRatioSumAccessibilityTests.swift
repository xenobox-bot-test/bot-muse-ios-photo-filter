import CoreImage
import XCTest
@testable import PhotoFilterCore

@MainActor
final class ShorterSideRatioSumAccessibilityTests: XCTestCase {
    func testShorterSideRatioSumAccessibilityText() {
        let image = CIImage(color: .white).cropped(to: CGRect(x: 0, y: 0, width: 3, height: 2))
        let model = PhotoEditorModel(original: image)
        XCTAssertEqual(model.shorterSideRatioSumAccessibilityText, "사진 짧은 변 비율 합, 짧은 변 비율 합 1.42")
    }
}
