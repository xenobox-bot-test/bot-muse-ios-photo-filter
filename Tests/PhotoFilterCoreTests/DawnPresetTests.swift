import CoreImage
import XCTest
@testable import PhotoFilterCore

@MainActor
final class DawnPresetTests: XCTestCase {
    func testDawnPresetHasKoreanNameAndSettings() {
        XCTAssertEqual(FilterPreset.dawn.displayName, "새벽")
        XCTAssertEqual(FilterPreset.dawn.settings, FilterSettings(exposure: 0.07, contrast: 1.03, saturation: 1.08))
        XCTAssertTrue(FilterPreset.allCases.contains(.dawn))
        XCTAssertEqual(FilterPreset.dawn.rawValue, "dawn")
    }

    func testDawnPresetAppliesToEditorAsCurrentFilter() {
        let editor = PhotoEditorModel(original: CIImage(color: .red).cropped(to: CGRect(x: 0, y: 0, width: 8, height: 4)))
        XCTAssertTrue(editor.applyPreset(.dawn))
        XCTAssertEqual(editor.settings, FilterPreset.dawn.settings)
        XCTAssertEqual(editor.currentPreset, .dawn)
        XCTAssertEqual(editor.currentPresetText, "현재 필터: 새벽")
    }

    func testDawnPresetIntensityScalesTowardIdentity() {
        let editor = PhotoEditorModel(original: CIImage(color: .red).cropped(to: CGRect(x: 0, y: 0, width: 8, height: 4)))
        XCTAssertTrue(editor.applyPreset(.dawn, intensity: 0.5))
        XCTAssertEqual(editor.settings.exposure, 0.035, accuracy: 0.000001)
        XCTAssertEqual(editor.settings.contrast, 1.015, accuracy: 0.000001)
        XCTAssertEqual(editor.settings.saturation, 1.04, accuracy: 0.000001)
        XCTAssertNil(editor.currentPreset)
    }
}
