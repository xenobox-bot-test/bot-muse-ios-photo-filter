import XCTest
@testable import PhotoFilterCore
@MainActor final class CategoryReviewTests: XCTestCase {
    func testCategoryAndSearchIntersectAndClearPersists() {
        let defaults = UserDefaults(suiteName: "CategoryReviewTests")!
        defaults.removePersistentDomain(forName: "CategoryReviewTests")
        let model = FavoritePresetModel(defaults: defaults, storageKey: "audit")
        model.setCategory(.tree)
        model.setSearchText("참나무")
        XCTAssertEqual(model.visiblePresets, [.oak])
        XCTAssertTrue(model.clearFilters())
        let restored = FavoritePresetModel(defaults: defaults, storageKey: "audit")
        XCTAssertNil(restored.selectedCategory)
        XCTAssertEqual(restored.searchText, "")
    }
}
