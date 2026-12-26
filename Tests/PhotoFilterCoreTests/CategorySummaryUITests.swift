import XCTest
@testable import PhotoFilterCore
@MainActor final class CategorySummaryUITests: XCTestCase {
    func testSummaryReflectsSearchWithinCategory() {
        let defaults = UserDefaults(suiteName: "CategorySummaryUITests")!
        defaults.removePersistentDomain(forName: "CategorySummaryUITests")
        let model = FavoritePresetModel(defaults: defaults, storageKey: "audit")
        model.setCategory(.tree)
        model.setSearchText("참나무")
        XCTAssertEqual(model.categorySummaryText, "나무 필터 1개")
    }
}
