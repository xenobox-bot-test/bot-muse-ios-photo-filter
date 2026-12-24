import CoreImage
import XCTest
@testable import PhotoFilterCore

@MainActor
final class ResetResultBoundaryTests: XCTestCase {
    private func editor() -> PhotoEditorModel {
        PhotoEditorModel(original: CIImage(color: .red).cropped(to: CGRect(x: 0, y: 0, width: 40, height: 20)))
    }

    func testResetReportsUnchanged() {
        XCTAssertFalse(editor().reset())
    }

    func testResetReportsSettingsChange() {
        let editor = editor()
        editor.applySettings(FilterSettings(exposure: 1, contrast: 1, saturation: 1))
        XCTAssertTrue(editor.reset())
    }

    func testResetReportsComparisonChange() {
        let editor = editor()
        editor.setComparisonFraction(0.1)
        XCTAssertTrue(editor.reset())
    }
}
