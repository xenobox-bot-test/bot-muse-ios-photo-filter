import XCTest
@testable import PhotoFilterCore
@MainActor final class RecentCategoryNamesTests: XCTestCase {
    func testRecentNamesByCategory() {
        let defaults = UserDefaults(suiteName: "RecentCategoryNamesTests")!
        defaults.removePersistentDomain(forName: "RecentCategoryNamesTests")
        let model = RecentPresetModel(defaults: defaults, storageKey: "audit", limit: 10)
        model.record(.oak)
        model.record(.vivid)
        XCTAssertEqual(model.recentNames(in: .tree), "참나무")
    }
}
