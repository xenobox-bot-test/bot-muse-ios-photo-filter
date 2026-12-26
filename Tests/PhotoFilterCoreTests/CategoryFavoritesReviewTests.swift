import XCTest
@testable import PhotoFilterCore
@MainActor final class CategoryFavoritesReviewTests: XCTestCase {
    func testRemovingLastFavoriteInCategoryLeavesEmptyMessage() {
        let defaults = UserDefaults(suiteName: "CategoryFavoritesReviewTests")!
        defaults.removePersistentDomain(forName: "CategoryFavoritesReviewTests")
        let model = FavoritePresetModel(defaults: defaults, storageKey: "audit")
        model.toggle(.oak)
        model.setCategory(.tree)
        model.toggleFavoritesOnly()
        XCTAssertEqual(model.visiblePresets, [.oak])
        model.toggle(.oak)
        XCTAssertTrue(model.visiblePresets.allSatisfy { $0.category == .tree })
        XCTAssertFalse(model.showsFavoritesOnly)
    }
}
