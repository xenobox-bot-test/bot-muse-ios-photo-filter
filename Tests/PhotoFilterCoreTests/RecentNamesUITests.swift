import XCTest
@testable import PhotoFilterCore
@MainActor final class RecentNamesUITests: XCTestCase {
    func testRecentNamesForUI() {
        let defaults = UserDefaults(suiteName: "RecentNamesUITests")!
        defaults.removePersistentDomain(forName: "RecentNamesUITests")
        let model = RecentPresetModel(defaults: defaults, storageKey: "audit")
        XCTAssertTrue(model.recentNames(in: .tree).isEmpty)
        model.record(.oak)
        XCTAssertEqual(model.recentNames(in: .tree), "참나무")
    }
}
