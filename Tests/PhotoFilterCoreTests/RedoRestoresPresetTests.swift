import CoreImage
import XCTest
@testable import PhotoFilterCore

@MainActor
final class RedoRestoresPresetTests: XCTestCase {
    func testUndoThenRedoRestoresScaledPresetAndLiveIntensity() {
        let model = PhotoEditorModel(original: CIImage(color: .red).cropped(to: CGRect(x: 0, y: 0, width: 8, height: 4)))
        model.applyPreset(.vivid, intensity: 0.5)
        XCTAssertTrue(model.undo())
        XCTAssertNil(model.lastAppliedPreset)
        XCTAssertTrue(model.redo())
        XCTAssertEqual(model.lastAppliedPreset, .vivid)
        XCTAssertEqual(model.currentPresetText, "현재 필터: 선명하게 50%")
        XCTAssertTrue(model.reapplyLastPreset(intensity: 1))
        XCTAssertEqual(model.currentPresetText, "현재 필터: 선명하게")
    }

    func testOldEditStateJSONStillDecodes() throws {
        let json = #"{"settings":{"exposure":0,"contrast":1,"saturation":1},"quarterTurns":0}"#
        let state = try JSONDecoder().decode(EditState.self, from: Data(json.utf8))
        XCTAssertNil(state.presetRawValue)
        XCTAssertEqual(state.presetIntensity, 1)
    }
}
