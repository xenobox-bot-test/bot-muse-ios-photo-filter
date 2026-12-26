import XCTest
@testable import PhotoFilterCore
@MainActor final class CategoryClearFavoritesTests: XCTestCase {
    func testClearFavoritesOnlyAffectsCategory() {
        let defaults = UserDefaults(suiteName: "CategoryClearFavoritesTests")!
        defaults.removePersistentDomain(forName: "CategoryClearFavoritesTests")
        let model = FavoritePresetModel(defaults: defaults, storageKey: "audit")
        model.toggle(.oak)
        model.toggle(.vivid)
        model.clearFavorites(in: .tree)
        XCTAssertFalse(model.isFavorite(.oak))
        XCTAssertTrue(model.isFavorite(.vivid))
    }
}
