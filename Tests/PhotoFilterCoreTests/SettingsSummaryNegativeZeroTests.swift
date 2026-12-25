import CoreImage
import XCTest
@testable import PhotoFilterCore

@MainActor
final class SettingsSummaryNegativeZeroTests: XCTestCase {
    func testSettingsSummaryNormalizesValuesThatRoundToZero() {
        let image = CIImage(color: .white).cropped(to: CGRect(x: 0, y: 0, width: 1, height: 1))
        let model = PhotoEditorModel(original: image, settings: FilterSettings(exposure: -0.04, contrast: 1, saturation: 1))
        XCTAssertEqual(model.settingsSummaryText, "노출 0.0 · 대비 1.0 · 채도 1.0")
        XCTAssertEqual(model.settingsSummaryAccessibilityText, "편집 설정, 노출 0.0 · 대비 1.0 · 채도 1.0")
    }
}
