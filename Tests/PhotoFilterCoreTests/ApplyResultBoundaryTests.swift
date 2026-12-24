import CoreImage
import Foundation
import XCTest
@testable import PhotoFilterCore

@MainActor
final class ApplyResultBoundaryTests: XCTestCase {
    private func editor() -> PhotoEditorModel {
        PhotoEditorModel(original: CIImage(color: .red).cropped(to: CGRect(x: 0, y: 0, width: 40, height: 20)))
    }

    private func model() -> CustomPresetModel {
        CustomPresetModel(store: PresetStore(fileURL: FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)))
    }

    func testApplyByName() {
        let model = model()
        let editor = editor()
        model.save(name: "Warm", settings: FilterSettings(exposure: 1, contrast: 1, saturation: 1))
        XCTAssertTrue(model.apply(name: " warm ", to: editor))
        XCTAssertEqual(editor.settings.exposure, 1)
    }

    func testApplyMissingByName() {
        XCTAssertFalse(model().apply(name: "없음", to: editor()))
    }

    func testApplyByNameKeepsEditorOnFailure() {
        let editor = editor()
        model().apply(name: "없음", to: editor)
        XCTAssertEqual(editor.settings, .identity)
    }
}
