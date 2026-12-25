import CoreImage
import XCTest
@testable import PhotoFilterCore

@MainActor
final class CustomPresetClearsLastPresetTests: XCTestCase {
    func testApplyingCustomPresetStopsLiveIntensityReapply() {
        let url = FileManager.default.temporaryDirectory.appendingPathComponent("\(UUID().uuidString).json")
        let presets = CustomPresetModel(store: PresetStore(fileURL: url))
        let settings = FilterSettings(exposure: 0.4, contrast: 1.1, saturation: 0.9)
        XCTAssertTrue(presets.save(name: "내 프리셋", settings: settings))
        let editor = PhotoEditorModel(original: CIImage(color: .red).cropped(to: CGRect(x: 0, y: 0, width: 8, height: 4)))
        editor.applyPreset(.vivid, intensity: 0.5)
        XCTAssertTrue(presets.apply(name: "내 프리셋", to: editor))
        XCTAssertNil(editor.lastAppliedPreset)
        XCTAssertFalse(editor.reapplyLastPreset(intensity: 1))
        XCTAssertEqual(editor.settings, settings)
        try? FileManager.default.removeItem(at: url)
    }
}
