import XCTest
@testable import PhotoFilterCore
@MainActor final class CategoryFavoriteSummaryTests: XCTestCase {
    func testSummaryCountsFavoritesByCategory() {
        let defaults = UserDefaults(suiteName: "CategoryFavoriteSummaryTests")!
        defaults.removePersistentDomain(forName: "CategoryFavoriteSummaryTests")
        let model = FavoritePresetModel(defaults: defaults, storageKey: "audit")
        model.toggle(.oak)
        XCTAssertTrue(model.categoryFavoriteSummaryText.contains("나무 1개"))
    }
}
