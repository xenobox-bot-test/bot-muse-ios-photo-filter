import CoreImage
import XCTest
@testable import PhotoFilterCore

@MainActor
final class AverageShareAccessibilityTests: XCTestCase {
    func testAverageShareAccessibilityText() {
        let image = CIImage(color: .white).cropped(to: CGRect(x: 0, y: 0, width: 3, height: 2))
        let model = PhotoEditorModel(original: image)
        XCTAssertEqual(model.averageShareAccessibilityText, "사진 평균 비중, 평균 비중 50.0%")
    }
}
