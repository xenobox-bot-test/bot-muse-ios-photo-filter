import CoreImage
import XCTest
@testable import PhotoFilterCore

@MainActor
final class PresetApplyBoundaryTests: XCTestCase {
    private func editor() -> PhotoEditorModel {
        PhotoEditorModel(original: CIImage(color: .red).cropped(to: CGRect(x: 0, y: 0, width: 40, height: 20)))
    }

    func testOriginalPresetIsIgnored() {
        XCTAssertFalse(editor().applyPreset(.original))
    }

    func testVividPresetApplies() {
        XCTAssertTrue(editor().applyPreset(.vivid))
    }

    func testSamePresetIsIgnored() {
        let editor = editor()
        editor.applyPreset(.mono)
        XCTAssertFalse(editor.applyPreset(.mono))
    }
}
