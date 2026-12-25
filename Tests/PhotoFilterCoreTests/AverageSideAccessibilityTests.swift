import CoreImage
import XCTest
@testable import PhotoFilterCore

@MainActor
final class AverageSideAccessibilityTests: XCTestCase {
    func testAverageSideAccessibilityText() {
        let image = CIImage(color: .white).cropped(to: CGRect(x: 0, y: 0, width: 3, height: 2))
        let model = PhotoEditorModel(original: image)
        XCTAssertEqual(model.averageSideAccessibilityText, "사진 평균 변, 평균 변 2.5")
    }
}
