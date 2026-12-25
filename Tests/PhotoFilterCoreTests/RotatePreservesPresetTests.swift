import CoreImage
import XCTest
@testable import PhotoFilterCore

@MainActor
final class RotatePreservesPresetTests: XCTestCase {
    func testRotateAndCropKeepScaledPresetLive() {
        let model = PhotoEditorModel(original: CIImage(color: .red).cropped(to: CGRect(x: 0, y: 0, width: 8, height: 4)))
        model.applyPreset(.vivid, intensity: 0.5)
        model.rotate()
        XCTAssertEqual(model.selectedPreset, .vivid)
        XCTAssertTrue(model.reapplyLastPreset(intensity: 0.25))
        model.cropToCenterSquare()
        XCTAssertEqual(model.currentPresetText, "현재 필터: 선명하게 25%")
        XCTAssertTrue(model.undo())
        XCTAssertEqual(model.selectedPreset, .vivid)
    }
}
