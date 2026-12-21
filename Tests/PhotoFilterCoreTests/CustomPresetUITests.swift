import CoreImage
import XCTest
@testable import PhotoFilterCore

@MainActor
final class CustomPresetUITests: XCTestCase {
    private func makeStore() -> PresetStore {
        PresetStore(fileURL: FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString).appendingPathComponent("presets.json"))
    }

    func testSaveReloadReplaceAndDelete() {
        let store = makeStore()
        let model = CustomPresetModel(store: store)
        XCTAssertTrue(model.save(name: "여름", settings: FilterPreset.vivid.settings))
        XCTAssertTrue(model.save(name: "여름", settings: FilterPreset.mono.settings))
        XCTAssertEqual(model.presets.count, 1)
        let reloaded = CustomPresetModel(store: store)
        XCTAssertEqual(reloaded.presets.first?.settings, FilterPreset.mono.settings)
        reloaded.delete(reloaded.presets[0])
        XCTAssertTrue(CustomPresetModel(store: store).presets.isEmpty)
    }

    func testEmptyNameIsRejected() {
        let model = CustomPresetModel(store: makeStore())
        XCTAssertFalse(model.save(name: "  ", settings: .identity))
        XCTAssertNotNil(model.errorMessage)
    }

    func testApplyCustomPresetSupportsUndo() {
        let model = CustomPresetModel(store: makeStore())
        model.save(name: "흑백", settings: FilterPreset.mono.settings)
        let editor = PhotoEditorModel(original: CIImage(color: .red).cropped(to: CGRect(x: 0, y: 0, width: 2, height: 2)))
        model.apply(model.presets[0], to: editor)
        XCTAssertEqual(editor.settings, FilterPreset.mono.settings)
        editor.undo()
        XCTAssertEqual(editor.settings, .identity)
    }
}
