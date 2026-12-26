import XCTest
@testable import PhotoFilterCore
@MainActor final class RecentCategoryEmptySummaryTests: XCTestCase {
    func testEmptySummary() {
        let defaults = UserDefaults(suiteName: "RecentCategoryEmptySummaryTests")!
        defaults.removePersistentDomain(forName: "RecentCategoryEmptySummaryTests")
        let model = RecentPresetModel(defaults: defaults, storageKey: "audit", limit: 10)
        XCTAssertEqual(model.recentCategorySummaryOrEmptyText, "최근 사용 없음")
        model.record(.oak)
        XCTAssertTrue(model.recentCategorySummaryOrEmptyText.contains("나무"))
    }
}
