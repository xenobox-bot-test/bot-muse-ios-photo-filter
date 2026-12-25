import XCTest
@testable import PhotoFilterCore

@MainActor
final class FavoriteSortSelectedMarkTests: XCTestCase {
    func testSortButtonMarksFavoritesFirstState() {
        let suite = "FavoriteSortSelectedMarkTests-\(UUID().uuidString)"
        let defaults = UserDefaults(suiteName: suite)!
        defaults.removePersistentDomain(forName: suite)
        let model = FavoritePresetModel(defaults: defaults)
        XCTAssertEqual(model.sortFavoritesFirstTitle, "✓ 즐겨찾기 먼저")
        XCTAssertFalse(model.toggleSortsFavoritesFirst())
        XCTAssertEqual(model.sortFavoritesFirstTitle, "기본 순서")
        XCTAssertTrue(model.toggleSortsFavoritesFirst())
        XCTAssertEqual(model.sortFavoritesFirstTitle, "✓ 즐겨찾기 먼저")
        defaults.removePersistentDomain(forName: suite)
    }
}
