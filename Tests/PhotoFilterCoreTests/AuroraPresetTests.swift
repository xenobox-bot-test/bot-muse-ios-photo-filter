import CoreImage
import XCTest
@testable import PhotoFilterCore

@MainActor
final class AuroraPresetTests: XCTestCase {
    func testAuroraPresetHasKoreanNameAndSettings() {
        XCTAssertEqual(FilterPreset.aurora.displayName, "오로라")
        XCTAssertEqual(FilterPreset.aurora.settings, FilterSettings(exposure: -0.06, contrast: 1.2, saturation: 1.38))
        XCTAssertTrue(FilterPreset.allCases.contains(.aurora))
    }

    func testAuroraPresetAppliesToEditorAndIsSearchableByName() {
        let editor = PhotoEditorModel(original: CIImage(color: .red).cropped(to: CGRect(x: 0, y: 0, width: 8, height: 4)))
        XCTAssertTrue(editor.applyPreset(.aurora))
        XCTAssertEqual(editor.settings, FilterPreset.aurora.settings)
        XCTAssertEqual(editor.currentPresetText, "현재 필터: 오로라")
    }
}
