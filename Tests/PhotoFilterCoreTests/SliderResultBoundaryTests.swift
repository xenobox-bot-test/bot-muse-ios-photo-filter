import CoreImage
import XCTest
@testable import PhotoFilterCore

@MainActor
final class SliderResultBoundaryTests: XCTestCase {
    private func editor() -> PhotoEditorModel {
        PhotoEditorModel(original: CIImage(color: .red).cropped(to: CGRect(x: 0, y: 0, width: 40, height: 20)))
    }

    func testResetSettingsUnchanged() {
        XCTAssertFalse(editor().resetSettings())
    }

    func testResetSettingsChanged() {
        let editor = editor()
        editor.updateSettings { $0.exposure = 1 }
        XCTAssertTrue(editor.resetSettings())
        XCTAssertTrue(editor.settings.isIdentity)
    }

    func testResetSettingsKeepsRotation() {
        let editor = editor()
        editor.rotate()
        editor.resetSettings()
        XCTAssertEqual(editor.quarterTurns, 1)
    }
}
