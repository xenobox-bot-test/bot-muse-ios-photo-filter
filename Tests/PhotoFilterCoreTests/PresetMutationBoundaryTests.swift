import XCTest
@testable import PhotoFilterCore

final class PresetMutationBoundaryTests: XCTestCase {
    func testNameMutationIsTrimmedAndBounded() {
        var preset = CustomPreset(name: "프리셋", settings: .identity)
        preset.name = "  " + String(repeating: "가", count: 200) + "  "
        XCTAssertEqual(preset.name.count, 80)
    }

    func testSettingsMutationIsClamped() {
        var preset = CustomPreset(name: "프리셋", settings: .identity)
        preset.settings.exposure = 99
        preset.settings.contrast = .nan
        preset.settings.saturation = -99
        XCTAssertEqual(preset.settings, FilterSettings(exposure: 2, contrast: 1, saturation: 0))
    }

    func testAccessibilitySummaryUsesNormalizedName() {
        var preset = CustomPreset(name: "프리셋", settings: .identity)
        preset.name = "  따뜻하게  "
        XCTAssertTrue(preset.accessibilitySummaryText.hasPrefix("프리셋 따뜻하게"))
    }
}
