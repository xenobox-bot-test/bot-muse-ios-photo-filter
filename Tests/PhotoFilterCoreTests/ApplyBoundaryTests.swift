import CoreImage
import Foundation
import XCTest
@testable import PhotoFilterCore

@MainActor
final class ApplyBoundaryTests: XCTestCase {
    private func editor() -> PhotoEditorModel {
        PhotoEditorModel(original: CIImage(color: .red).cropped(to: CGRect(x: 0, y: 0, width: 40, height: 20)))
    }

    private func model() -> CustomPresetModel {
        CustomPresetModel(store: PresetStore(fileURL: FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)))
    }

    func testKnownPresetApplies() {
        let model = model()
        let editor = editor()
        model.save(name: "따뜻함", settings: FilterSettings(exposure: 1, contrast: 1, saturation: 1))
        XCTAssertTrue(model.apply(model.presets[0], to: editor))
        XCTAssertEqual(editor.settings.exposure, 1)
    }

    func testUnknownPresetDoesNotApply() {
        let model = model()
        let editor = editor()
        XCTAssertFalse(model.apply(CustomPreset(name: "없음", settings: FilterSettings(exposure: 1, contrast: 1, saturation: 1)), to: editor))
        XCTAssertEqual(editor.settings, .identity)
    }

    func testDeletedPresetDoesNotApply() {
        let model = model()
        let editor = editor()
        model.save(name: "따뜻함", settings: FilterSettings(exposure: 1, contrast: 1, saturation: 1))
        let preset = model.presets[0]
        model.delete(preset)
        XCTAssertFalse(model.apply(preset, to: editor))
    }
}
