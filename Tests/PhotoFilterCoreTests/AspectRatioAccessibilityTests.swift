import CoreImage
import XCTest
@testable import PhotoFilterCore

@MainActor
final class AspectRatioAccessibilityTests: XCTestCase {
    func testAspectRatioAccessibilityText() {
        let image = CIImage(color: .white).cropped(to: CGRect(x: 0, y: 0, width: 3, height: 2))
        let model = PhotoEditorModel(original: image)
        XCTAssertEqual(model.aspectRatioAccessibilityText, "사진 비율, 비율 1.50:1")
    }
}
