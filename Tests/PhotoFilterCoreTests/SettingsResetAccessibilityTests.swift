import CoreImage
import XCTest
@testable import PhotoFilterCore

@MainActor
final class SettingsResetAccessibilityTests: XCTestCase {
    func testSettingsResetAccessibilityText() {
        let image = CIImage(color: .white).cropped(to: CGRect(x: 0, y: 0, width: 3, height: 2))
        let model = PhotoEditorModel(original: image)
        XCTAssertEqual(model.settingsResetAccessibilityText, "슬라이더 초기화, 이미 기본값이에요")
        model.stepExposure(by: 0.2)
        XCTAssertTrue(model.settingsResetAccessibilityText.hasPrefix("슬라이더 초기화, 지금은 노출 0.2"))
    }
}
