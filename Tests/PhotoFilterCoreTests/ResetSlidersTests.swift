import CoreImage
import XCTest
@testable import PhotoFilterCore

@MainActor
final class ResetSlidersTests: XCTestCase {
    func testResetSettingsKeepsRotation() {
        let editor = PhotoEditorModel(original: CIImage(color: .red).cropped(to: CGRect(x: 0, y: 0, width: 8, height: 4)))
        editor.applyPreset(.vivid)
        editor.rotate()
        XCTAssertTrue(editor.resetSettings())
        XCTAssertTrue(editor.settings.isIdentity)
        XCTAssertEqual(editor.quarterTurns, 1)
        XCTAssertFalse(editor.resetSettings())
    }
}
