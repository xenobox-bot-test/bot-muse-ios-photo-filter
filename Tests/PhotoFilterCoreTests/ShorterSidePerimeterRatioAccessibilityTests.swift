import CoreImage
import XCTest
@testable import PhotoFilterCore

@MainActor
final class ShorterSidePerimeterRatioAccessibilityTests: XCTestCase {
    func testShorterSidePerimeterRatioAccessibilityText() {
        let image = CIImage(color: .white).cropped(to: CGRect(x: 0, y: 0, width: 3, height: 2))
        let model = PhotoEditorModel(original: image)
        XCTAssertEqual(model.shorterSidePerimeterRatioAccessibilityText, "사진 짧은 변 둘레 비율, 짧은 변 대 둘레 0.20:1")
    }
}
