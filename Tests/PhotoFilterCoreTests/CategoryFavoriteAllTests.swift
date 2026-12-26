import XCTest
@testable import PhotoFilterCore
@MainActor final class CategoryFavoriteAllTests: XCTestCase {
    func testFavoriteAllMarksCategory() {
        let defaults = UserDefaults(suiteName: "CategoryFavoriteAllTests")!
        defaults.removePersistentDomain(forName: "CategoryFavoriteAllTests")
        let model = FavoritePresetModel(defaults: defaults, storageKey: "audit")
        model.favoriteAll(in: .basic)
        XCTAssertTrue(model.areAllFavorites(in: .basic))
        XCTAssertFalse(model.areAllFavorites(in: .tree))
    }
}
