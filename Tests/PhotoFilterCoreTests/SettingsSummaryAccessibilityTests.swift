import CoreImage
import XCTest
@testable import PhotoFilterCore

@MainActor
final class SettingsSummaryAccessibilityTests: XCTestCase {
    func testSettingsSummaryAccessibilityText() {
        let image = CIImage(color: .white).cropped(to: CGRect(x: 0, y: 0, width: 1, height: 1))
        let model = PhotoEditorModel(original: image)
        XCTAssertEqual(model.settingsSummaryAccessibilityText, "편집 설정, 노출 0.0 · 대비 1.0 · 채도 1.0")
    }
}
