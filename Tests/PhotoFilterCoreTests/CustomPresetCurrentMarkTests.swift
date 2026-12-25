import CoreImage
import XCTest
@testable import PhotoFilterCore

@MainActor
final class CustomPresetCurrentMarkTests: XCTestCase {
    func testApplyButtonMarksCurrentPreset() {
        let url = FileManager.default.temporaryDirectory.appendingPathComponent("custom-preset-current.json")
        let model = CustomPresetModel(store: PresetStore(fileURL: url))
        let preset = CustomPreset(name: "노을", settings: FilterPreset.sunset.settings)
        let editor = PhotoEditorModel(original: CIImage(color: .red).cropped(to: CGRect(x: 0, y: 0, width: 8, height: 4)))
        XCTAssertEqual(model.applyButtonTitle(for: preset, editor: editor), "노을")
        editor.applySettings(preset.settings)
        XCTAssertEqual(model.applyButtonTitle(for: preset, editor: editor), "✓ 노을")
    }
}
