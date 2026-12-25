import CoreImage
import XCTest
@testable import PhotoFilterCore

@MainActor
final class CurrentPresetAccessibilityTests: XCTestCase {
    func testCurrentPresetAccessibilityText() {
        let image = CIImage(color: .white).cropped(to: CGRect(x: 0, y: 0, width: 3, height: 2))
        let model = PhotoEditorModel(original: image)
        XCTAssertEqual(model.currentPresetAccessibilityText, "현재 필터, 원본입니다")
    }
}
