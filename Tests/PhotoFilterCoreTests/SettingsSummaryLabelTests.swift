import CoreImage
import XCTest
@testable import PhotoFilterCore

@MainActor
final class SettingsSummaryLabelTests: XCTestCase {
    private func makeModel() -> PhotoEditorModel {
        PhotoEditorModel(original: CIImage(color: .red).cropped(to: CGRect(x: 0, y: 0, width: 40, height: 20)))
    }

    func testDefaultSettingsSummaryText() {
        XCTAssertEqual(makeModel().settingsSummaryText, "노출 0.0 · 대비 1.0 · 채도 1.0")
    }

    func testSettingsSummaryTextAfterPreset() {
        let model = makeModel()
        model.applyPreset(.vivid)
        XCTAssertFalse(model.settingsSummaryText.isEmpty)
        XCTAssertTrue(model.settingsSummaryText.contains("채도"))
    }

    func testSettingsSummaryTextAfterReset() {
        let model = makeModel()
        model.applyPreset(.mono)
        model.reset()
        XCTAssertEqual(model.settingsSummaryText, "노출 0.0 · 대비 1.0 · 채도 1.0")
    }
}
