import XCTest
@testable import PhotoFilterCore

@MainActor
final class FavoriteSortCountTitleTests: XCTestCase {
    func testSortTitleShowsFavoriteCount() {
        let suite = "FavoriteSortCountTitleTests-\(UUID().uuidString)"
        let defaults = UserDefaults(suiteName: suite)!
        defaults.removePersistentDomain(forName: suite)
        let model = FavoritePresetModel(defaults: defaults)
        XCTAssertEqual(model.sortFavoritesFirstTitle, "✓ 즐겨찾기 먼저")
        model.toggle(.vivid)
        model.toggle(.mono)
        XCTAssertEqual(model.sortFavoritesFirstTitle, "✓ 즐겨찾기 2개 먼저")
        defaults.removePersistentDomain(forName: suite)
    }
}
