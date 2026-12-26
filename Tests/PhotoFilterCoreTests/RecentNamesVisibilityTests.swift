import XCTest
@testable import PhotoFilterCore
@MainActor final class RecentNamesVisibilityTests: XCTestCase {
    func testVisibilityToggle() {
        let defaults = UserDefaults(suiteName: "RecentNamesVisibilityTests")!
        defaults.removePersistentDomain(forName: "RecentNamesVisibilityTests")
        let model = RecentPresetModel(defaults: defaults, storageKey: "audit")
        model.record(.oak)
        XCTAssertTrue(model.isVisible)
        model.toggleVisibility()
        XCTAssertFalse(model.isVisible)
        XCTAssertEqual(model.recentNames(in: .tree), "참나무")
    }
}
