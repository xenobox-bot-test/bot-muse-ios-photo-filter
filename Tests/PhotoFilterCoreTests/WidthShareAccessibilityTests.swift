import CoreImage
import XCTest
@testable import PhotoFilterCore

@MainActor
final class WidthShareAccessibilityTests: XCTestCase {
    func testWidthShareAccessibilityText() {
        let image = CIImage(color: .white).cropped(to: CGRect(x: 0, y: 0, width: 3, height: 2))
        let model = PhotoEditorModel(original: image)
        XCTAssertEqual(model.widthShareAccessibilityText, "사진 가로 비중, 가로 비중 60.0%")
    }
}
