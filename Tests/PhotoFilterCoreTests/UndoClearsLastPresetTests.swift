import CoreImage
import XCTest
@testable import PhotoFilterCore

@MainActor
final class UndoClearsLastPresetTests: XCTestCase {
    func testUndoAwayFromPresetClearsLastPreset() {
        let model = PhotoEditorModel(original: CIImage(color: .red).cropped(to: CGRect(x: 0, y: 0, width: 8, height: 4)))
        model.applyPreset(.vivid, intensity: 0.5)
        XCTAssertTrue(model.undo())
        XCTAssertNil(model.lastAppliedPreset)
        XCTAssertFalse(model.reapplyLastPreset(intensity: 1))
        XCTAssertTrue(model.settings.isIdentity)
    }
}
