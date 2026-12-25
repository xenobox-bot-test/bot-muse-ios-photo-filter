import XCTest
@testable import PhotoFilterCore
@MainActor final class CategorySummaryTests: XCTestCase {
    func testCategorySummaryText() {
        let defaults = UserDefaults(suiteName: "CategorySummaryTests")!
        defaults.removePersistentDomain(forName: "CategorySummaryTests")
        let model = FavoritePresetModel(defaults: defaults, storageKey: "audit")
        model.setCategory(.basic)
        XCTAssertEqual(model.categorySummaryText, "기본 필터 3개")
    }
}
