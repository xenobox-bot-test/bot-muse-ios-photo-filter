import XCTest
@testable import PhotoFilterCore
@MainActor final class RecentClearCategoryTests: XCTestCase {
    func testClearRecentByCategory() {
        let defaults = UserDefaults(suiteName: "RecentClearCategoryTests")!
        defaults.removePersistentDomain(forName: "RecentClearCategoryTests")
        let model = RecentPresetModel(defaults: defaults, storageKey: "audit", limit: 10)
        model.record(.oak)
        model.record(.vivid)
        XCTAssertTrue(model.clearRecent(in: .tree))
        XCTAssertEqual(model.recent, [.vivid])
        XCTAssertFalse(model.clearRecent(in: .tree))
    }
}
