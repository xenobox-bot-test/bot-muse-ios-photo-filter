import XCTest
@testable import PhotoFilterCore

final class FilterSettingsNonFiniteBoundaryTests: XCTestCase {
    func testNaNValuesFallBackToIdentitySettings() {
        let settings = FilterSettings(exposure: .nan, contrast: .nan, saturation: .nan)
        XCTAssertEqual(settings, .identity)
    }

    func testPositiveInfinityValuesClampToUpperBounds() {
        let settings = FilterSettings(exposure: .infinity, contrast: .infinity, saturation: .infinity)
        XCTAssertEqual(settings.exposure, 2)
        XCTAssertEqual(settings.contrast, 1.5)
        XCTAssertEqual(settings.saturation, 2)
    }

    func testNegativeInfinityValuesClampToLowerBounds() {
        let settings = FilterSettings(exposure: -.infinity, contrast: -.infinity, saturation: -.infinity)
        XCTAssertEqual(settings.exposure, -2)
        XCTAssertEqual(settings.contrast, 0.5)
        XCTAssertEqual(settings.saturation, 0)
    }
}
