import CoreImage
import XCTest
@testable import PhotoFilterCore

@MainActor
final class SettingsApplyBoundaryTests: XCTestCase {
    private func editor() -> PhotoEditorModel {
        PhotoEditorModel(original: CIImage(color: .red).cropped(to: CGRect(x: 0, y: 0, width: 40, height: 20)))
    }

    func testSameSettingsAreIgnored() {
        XCTAssertFalse(editor().applySettings(.identity))
    }

    func testNewSettingsApply() {
        let editor = editor()
        XCTAssertTrue(editor.applySettings(FilterSettings(exposure: 1, contrast: 1, saturation: 1)))
        XCTAssertEqual(editor.settings.exposure, 1)
    }

    func testNewSettingsRecordHistory() {
        let editor = editor()
        editor.applySettings(FilterSettings(exposure: 1, contrast: 1, saturation: 1))
        XCTAssertTrue(editor.canUndo)
    }
}
