import XCTest
@testable import PhotoFilterCore

@MainActor
final class FavoritesEmptyStateTests: XCTestCase {
    func testEmptyFavoritesMessageOnlyShowsInFavoritesOnlyMode() {
        let suite = "favorites-empty-tests-\(UUID().uuidString)"
        let defaults = UserDefaults(suiteName: suite)!
        let model = FavoritePresetModel(defaults: defaults, storageKey: "favorites")
        XCTAssertEqual(model.emptyFavoritesMessage, "")
        model.toggleFavoritesOnly()
        XCTAssertEqual(model.emptyFavoritesMessage, "즐겨찾기한 필터가 없어요")
        model.toggle(.warm)
        XCTAssertEqual(model.emptyFavoritesMessage, "")
        defaults.removePersistentDomain(forName: suite)
    }
}
