import CoreImage
import XCTest
@testable import PhotoFilterCore

@MainActor
final class OriginalIntensityLabelTests: XCTestCase {
    func testOriginalPresetDoesNotShowIntensity() {
        let model = PhotoEditorModel(original: CIImage(color: .red).cropped(to: CGRect(x: 0, y: 0, width: 8, height: 4)))
        model.applyPreset(.vivid, intensity: 0.5)
        model.applyPreset(.original, intensity: 0.5)
        XCTAssertEqual(model.currentPresetText, "현재 필터: 원본")
        XCTAssertEqual(model.currentPresetAccessibilityText, "현재 필터, 원본입니다")
    }

    func testZeroIntensityShowsChosenPresetAtZero() {
        let model = PhotoEditorModel(original: CIImage(color: .red).cropped(to: CGRect(x: 0, y: 0, width: 8, height: 4)))
        model.applyPreset(.vivid, intensity: 0)
        XCTAssertEqual(model.currentPresetText, "현재 필터: 선명하게 0%")
    }
}
