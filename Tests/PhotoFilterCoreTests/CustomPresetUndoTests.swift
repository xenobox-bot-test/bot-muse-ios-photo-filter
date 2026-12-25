import CoreImage
import XCTest
@testable import PhotoFilterCore

@MainActor
final class CustomPresetUndoTests: XCTestCase {
    func testUndoAfterCustomPresetRestoresScaledPreset() {
        let directory = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        let presets = CustomPresetModel(store: PresetStore(fileURL: directory.appendingPathComponent("presets.json")))
        let editor = PhotoEditorModel(original: CIImage(color: .red).cropped(to: CGRect(x: 0, y: 0, width: 8, height: 4)))
        editor.applyPreset(.vivid, intensity: 0.5)
        XCTAssertTrue(presets.save(name: "내 것", settings: FilterSettings(exposure: 0.3, contrast: 1.2, saturation: 0.8)))
        XCTAssertTrue(presets.apply(name: "내 것", to: editor))
        XCTAssertNil(editor.lastAppliedPreset)
        XCTAssertTrue(editor.undo())
        XCTAssertEqual(editor.selectedPreset, .vivid)
        XCTAssertEqual(editor.currentPresetText, "현재 필터: 선명하게 50%")
        XCTAssertTrue(editor.redo())
        XCTAssertNil(editor.lastAppliedPreset)
    }
}
