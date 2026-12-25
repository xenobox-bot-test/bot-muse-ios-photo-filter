import CoreImage
import XCTest
@testable import PhotoFilterCore

@MainActor
final class RatioTotalHarmonicMeanAccessibilityTests: XCTestCase {
    func testRatioTotalHarmonicMeanAccessibilityText() {
        let image = CIImage(color: .white).cropped(to: CGRect(x: 0, y: 0, width: 3, height: 2))
        let model = PhotoEditorModel(original: image)
        XCTAssertEqual(model.ratioTotalHarmonicMeanAccessibilityText, "사진 비율 총합 조화 평균, 비율 총합 조화 평균 12.28")
    }
}
