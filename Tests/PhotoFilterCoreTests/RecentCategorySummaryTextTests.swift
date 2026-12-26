import XCTest
@testable import PhotoFilterCore
@MainActor final class RecentCategorySummaryTextTests: XCTestCase {
    func testSummaryNamesCounts() {
        let defaults = UserDefaults(suiteName: "RecentCategorySummaryTextTests")!
        defaults.removePersistentDomain(forName: "RecentCategorySummaryTextTests")
        let model = RecentPresetModel(defaults: defaults, storageKey: "audit")
        model.record(.oak)
        XCTAssertTrue(model.recentCategorySummaryText.contains("나무 1개"))
    }
}
