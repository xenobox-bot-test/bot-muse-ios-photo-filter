import CoreImage
import XCTest
@testable import PhotoFilterCore

@MainActor
final class CurrentFilterIntensityLabelTests: XCTestCase {
    func testScaledPresetShowsIntensityInLabel() {
        let model = PhotoEditorModel(original: CIImage(color: .red).cropped(to: CGRect(x: 0, y: 0, width: 8, height: 4)))
        model.applyPreset(.vivid, intensity: 0.5)
        XCTAssertEqual(model.currentPresetText, "현재 필터: 선명하게 50%")
        XCTAssertEqual(model.currentPresetAccessibilityText, "현재 필터, 선명하게 강도 50%입니다")
        model.reapplyLastPreset(intensity: 1)
        XCTAssertEqual(model.currentPresetText, "현재 필터: 선명하게")
    }

    func testManualEditShowsDirectAdjustment() {
        let model = PhotoEditorModel(original: CIImage(color: .red).cropped(to: CGRect(x: 0, y: 0, width: 8, height: 4)))
        model.applyPreset(.vivid, intensity: 0.5)
        model.applySettings(FilterSettings(exposure: 0.5, contrast: 1, saturation: 1))
        XCTAssertEqual(model.currentPresetText, "현재 필터: 직접 조정")
    }
}
