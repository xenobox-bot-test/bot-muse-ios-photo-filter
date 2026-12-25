import CoreImage
import XCTest
@testable import PhotoFilterCore

@MainActor
final class RainbowPresetTests: XCTestCase {
    func testRainbowPresetHasKoreanNameAndSettings() {
        XCTAssertEqual(FilterPreset.rainbow.displayName, "무지개")
        XCTAssertEqual(FilterPreset.rainbow.settings, FilterSettings(exposure: 0.09, contrast: 1.14, saturation: 1.45))
        XCTAssertTrue(FilterPreset.allCases.contains(.rainbow))
        XCTAssertEqual(FilterPreset.rainbow.rawValue, "rainbow")
    }

    func testRainbowPresetAppliesToEditorAsCurrentFilter() {
        let editor = PhotoEditorModel(original: CIImage(color: .red).cropped(to: CGRect(x: 0, y: 0, width: 8, height: 4)))
        XCTAssertTrue(editor.applyPreset(.rainbow))
        XCTAssertEqual(editor.settings, FilterPreset.rainbow.settings)
        XCTAssertEqual(editor.currentPreset, .rainbow)
        XCTAssertEqual(editor.currentPresetText, "현재 필터: 무지개")
    }

    func testRainbowPresetIntensityScalesTowardIdentity() {
        let editor = PhotoEditorModel(original: CIImage(color: .red).cropped(to: CGRect(x: 0, y: 0, width: 8, height: 4)))
        XCTAssertTrue(editor.applyPreset(.rainbow, intensity: 0.5))
        XCTAssertEqual(editor.settings.exposure, 0.045, accuracy: 0.000001)
        XCTAssertEqual(editor.settings.contrast, 1.07, accuracy: 0.000001)
        XCTAssertEqual(editor.settings.saturation, 1.225, accuracy: 0.000001)
        XCTAssertNil(editor.currentPreset)
    }
}
