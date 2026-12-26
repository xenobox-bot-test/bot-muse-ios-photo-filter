import XCTest
@testable import PhotoFilterCore
@MainActor final class CategoryRecentSummaryTests: XCTestCase {
    func testRecentCountByCategory() {
        let defaults = UserDefaults(suiteName: "CategoryRecentSummaryTests")!
        defaults.removePersistentDomain(forName: "CategoryRecentSummaryTests")
        let model = RecentPresetModel(defaults: defaults, storageKey: "audit")
        model.record(.oak)
        model.record(.vivid)
        XCTAssertEqual(model.recentCount(in: .tree), 1)
        XCTAssertEqual(model.recentCount(in: .basic), 1)
    }
}
