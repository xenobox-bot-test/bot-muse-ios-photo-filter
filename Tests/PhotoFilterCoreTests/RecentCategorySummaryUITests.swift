import XCTest
@testable import PhotoFilterCore
@MainActor final class RecentCategorySummaryUITests: XCTestCase {
    func testSummaryTextForUI() {
        let defaults = UserDefaults(suiteName: "RecentCategorySummaryUITests")!
        defaults.removePersistentDomain(forName: "RecentCategorySummaryUITests")
        let model = RecentPresetModel(defaults: defaults, storageKey: "audit", limit: 10)
        model.record(.oak)
        XCTAssertTrue(model.recentCategorySummaryText.contains("나무 1개"))
    }
}
