import XCTest
@testable import PhotoFilterCore

final class FilterSettingsMutationBoundaryTests: XCTestCase {
    func testExposureMutationIsClamped() {
        var settings = FilterSettings.identity
        settings.exposure = 99
        XCTAssertEqual(settings.exposure, 2)
        settings.exposure = .nan
        XCTAssertEqual(settings.exposure, 0)
    }

    func testContrastMutationIsClamped() {
        var settings = FilterSettings.identity
        settings.contrast = -99
        XCTAssertEqual(settings.contrast, 0.5)
        settings.contrast = .infinity
        XCTAssertEqual(settings.contrast, 1.5)
    }

    func testSaturationMutationIsClamped() {
        var settings = FilterSettings.identity
        settings.saturation = 99
        XCTAssertEqual(settings.saturation, 2)
        settings.saturation = .nan
        XCTAssertEqual(settings.saturation, 1)
    }
}
