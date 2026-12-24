import XCTest
@testable import PhotoFilterCore

final class SettingsResultBoundaryTests: XCTestCase {
    func testIdentitySettings() {
        XCTAssertTrue(FilterSettings.identity.isIdentity)
    }

    func testChangedSettings() {
        XCTAssertFalse(FilterSettings(exposure: 1, contrast: 1, saturation: 1).isIdentity)
    }

    func testClampedSettings() {
        XCTAssertTrue(FilterSettings(exposure: .nan, contrast: .nan, saturation: .nan).isIdentity)
    }
}
