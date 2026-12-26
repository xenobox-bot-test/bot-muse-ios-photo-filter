import XCTest
@testable import PhotoFilterCore
@MainActor final class CategoryVisibleSummaryTests: XCTestCase {
    func testVisibleSummary() {
        let defaults = UserDefaults(suiteName: "CategoryVisibleSummaryTests")!
        defaults.removePersistentDomain(forName: "CategoryVisibleSummaryTests")
        let model = FavoritePresetModel(defaults: defaults, storageKey: "audit")
        model.setCategory(.tree)
        XCTAssertTrue(model.visibleCategorySummaryText.contains("나무"))
        XCTAssertTrue(model.visibleCategorySummaryText.contains("보이는 필터"))
    }
}
