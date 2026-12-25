import CoreImage
import XCTest
@testable import PhotoFilterCore

@MainActor
final class ResetUndoPresetTests: XCTestCase {
    func testUndoAfterResetRestoresScaledPreset() {
        let model = PhotoEditorModel(original: CIImage(color: .red).cropped(to: CGRect(x: 0, y: 0, width: 8, height: 4)))
        model.applyPreset(.sunset, intensity: 0.5)
        model.reset()
        XCTAssertEqual(model.selectedPreset, .original)
        XCTAssertTrue(model.undo())
        XCTAssertEqual(model.selectedPreset, .sunset)
        XCTAssertEqual(model.currentPresetText, "현재 필터: 노을 50%")
        XCTAssertTrue(model.redo())
        XCTAssertEqual(model.selectedPreset, .original)
    }
}
