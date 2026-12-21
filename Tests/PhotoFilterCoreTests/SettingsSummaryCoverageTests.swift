import CoreImage
import XCTest
@testable import PhotoFilterCore

@MainActor
final class SettingsSummaryCoverageTests: XCTestCase {
    private func makeModel() -> PhotoEditorModel {
        PhotoEditorModel(original: CIImage(color: .red).cropped(to: CGRect(x: 0, y: 0, width: 40, height: 20)))
    }

    func testSettingsSummaryTextAfterDirectSettings() {
        let model = makeModel()
        model.applySettings(FilterSettings(exposure: 0.5, contrast: 1.2, saturation: 0.8))
        XCTAssertEqual(model.settingsSummaryText, "노출 0.5 · 대비 1.2 · 채도 0.8")
    }

    func testSettingsSummaryTextFollowsUndoAndRedo() {
        let model = makeModel()
        model.applySettings(FilterSettings(exposure: -1, contrast: 1, saturation: 1))
        model.undo()
        XCTAssertEqual(model.settingsSummaryText, "노출 0.0 · 대비 1.0 · 채도 1.0")
        model.redo()
        XCTAssertEqual(model.settingsSummaryText, "노출 -1.0 · 대비 1.0 · 채도 1.0")
    }

    func testSettingsSummaryTextUsesClampedSettings() {
        let model = makeModel()
        model.applySettings(FilterSettings(exposure: 9, contrast: 9, saturation: 9))
        XCTAssertEqual(model.settingsSummaryText, "노출 2.0 · 대비 1.5 · 채도 2.0")
    }
}
