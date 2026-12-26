import XCTest
@testable import PhotoFilterCore
@MainActor final class ClearFiltersTests: XCTestCase {
    func testClearFiltersResetsCategorySearchAndFavoritesOnly() {
        let defaults = UserDefaults(suiteName: "ClearFiltersTests")!
        defaults.removePersistentDomain(forName: "ClearFiltersTests")
        let model = FavoritePresetModel(defaults: defaults, storageKey: "audit")
        model.setCategory(.tree); model.setSearchText("나무"); model.toggleFavoritesOnly()
        XCTAssertTrue(model.clearFilters())
        XCTAssertNil(model.selectedCategory); XCTAssertEqual(model.searchText, ""); XCTAssertFalse(model.showsFavoritesOnly)
        XCTAssertFalse(model.clearFilters())
    }
}
