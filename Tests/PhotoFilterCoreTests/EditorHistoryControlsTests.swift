import CoreImage
import XCTest
@testable import PhotoFilterCore

@MainActor
final class EditorHistoryControlsTests: XCTestCase {
    private func makeModel() -> PhotoEditorModel {
        let image = CIImage(color: .blue).cropped(to: CGRect(x: 0, y: 0, width: 8, height: 4))
        return PhotoEditorModel(original: image)
    }

    func testPresetUndoAndRedo() {
        let model = makeModel()
        XCTAssertFalse(model.canUndo)
        model.applyPreset(.mono)
        XCTAssertEqual(model.settings, FilterPreset.mono.settings)
        XCTAssertTrue(model.canUndo)
        model.undo()
        XCTAssertEqual(model.settings, .identity)
        XCTAssertTrue(model.canRedo)
        model.redo()
        XCTAssertEqual(model.settings, FilterPreset.mono.settings)
    }

    func testRotateSwapsExtentAndUndoRestores() {
        let model = makeModel()
        model.rotate()
        XCTAssertEqual(model.quarterTurns, 1)
        XCTAssertEqual(model.edited.extent.width, 4, accuracy: 0.001)
        XCTAssertEqual(model.edited.extent.height, 8, accuracy: 0.001)
        model.undo()
        XCTAssertEqual(model.quarterTurns, 0)
        XCTAssertEqual(model.edited.extent.width, 8, accuracy: 0.001)
    }

    func testResetAndExport() {
        let model = makeModel()
        model.applyPreset(.vivid)
        model.rotate()
        XCTAssertNotNil(model.export(format: .png))
        model.reset()
        XCTAssertEqual(model.settings, .identity)
        XCTAssertEqual(model.quarterTurns, 0)
        model.undo()
        XCTAssertEqual(model.settings, FilterPreset.vivid.settings)
        XCTAssertEqual(model.quarterTurns, 1)
    }
}
