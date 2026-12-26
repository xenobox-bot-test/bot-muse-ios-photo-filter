import XCTest
@testable import PhotoFilterCore
@MainActor final class CategoryFavoriteToggleAllTests: XCTestCase {
    func testToggleAllFavorites() {
        let defaults = UserDefaults(suiteName: "CategoryFavoriteToggleAllTests")!
        defaults.removePersistentDomain(forName: "CategoryFavoriteToggleAllTests")
        let model = FavoritePresetModel(defaults: defaults, storageKey: "audit")
        model.toggleAllFavorites(in: .basic)
        XCTAssertTrue(model.areAllFavorites(in: .basic))
        model.toggleAllFavorites(in: .basic)
        XCTAssertEqual(model.favoriteCount(in: .basic), 0)
    }
}
