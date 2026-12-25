import CoreImage
import XCTest
@testable import PhotoFilterCore

@MainActor
final class ResetClearsLastPresetTests: XCTestCase {
    func testResetSettingsClearsLastPresetAndLabel() {
        let model = PhotoEditorModel(original: CIImage(color: .red).cropped(to: CGRect(x: 0, y: 0, width: 8, height: 4)))
        model.applyPreset(.vivid, intensity: 0.5)
        XCTAssertTrue(model.resetSettings())
        XCTAssertNil(model.lastAppliedPreset)
        XCTAssertEqual(model.currentPresetText, "현재 필터: 원본")
        XCTAssertFalse(model.reapplyLastPreset(intensity: 0.5))
    }

    func testFullResetClearsLastPreset() {
        let model = PhotoEditorModel(original: CIImage(color: .red).cropped(to: CGRect(x: 0, y: 0, width: 8, height: 4)))
        model.applyPreset(.mono, intensity: 0.5)
        XCTAssertTrue(model.reset())
        XCTAssertNil(model.lastAppliedPreset)
        XCTAssertEqual(model.lastAppliedIntensity, 1)
    }
}
