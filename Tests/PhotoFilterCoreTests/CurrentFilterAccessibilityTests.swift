import CoreImage
import XCTest
@testable import PhotoFilterCore

@MainActor
final class CurrentFilterAccessibilityTests: XCTestCase {
    func testCurrentFilterAccessibilityText() {
        let image = CIImage(color: .white).cropped(to: CGRect(x: 0, y: 0, width: 1, height: 1))
        let model = PhotoEditorModel(original: image)
        XCTAssertEqual(model.currentPresetAccessibilityText, "현재 필터, 원본입니다")
    }
}
