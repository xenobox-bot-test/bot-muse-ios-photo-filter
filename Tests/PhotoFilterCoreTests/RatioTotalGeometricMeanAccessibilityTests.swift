import CoreImage
import XCTest
@testable import PhotoFilterCore

@MainActor
final class RatioTotalGeometricMeanAccessibilityTests: XCTestCase {
    func testRatioTotalGeometricMeanAccessibilityText() {
        let image = CIImage(color: .white).cropped(to: CGRect(x: 0, y: 0, width: 3, height: 2))
        let model = PhotoEditorModel(original: image)
        XCTAssertEqual(model.ratioTotalGeometricMeanAccessibilityText, "사진 비율 총합 기하 평균, 비율 총합 기하 평균 14.36")
    }
}
