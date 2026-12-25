import XCTest
@testable import PhotoFilterCore

@MainActor
final class FavoriteSortOrderTests: XCTestCase {
    func testSortsFavoritesFirstDefaultsOnPersistsAndRestoresDefaultOrder() {
        let suite = "FavoriteSortOrderTests-\(UUID().uuidString)"
        let defaults = UserDefaults(suiteName: suite)!
        defaults.removePersistentDomain(forName: suite)
        let model = FavoritePresetModel(defaults: defaults)
        XCTAssertTrue(model.sortsFavoritesFirst)
        model.toggle(.mono)
        XCTAssertEqual(model.orderedPresets.first, .mono)
        XCTAssertFalse(model.toggleSortsFavoritesFirst())
        XCTAssertEqual(model.orderedPresets, FilterPreset.allCases)
        XCTAssertEqual(model.sortFavoritesFirstTitle, "기본 순서")
        let restored = FavoritePresetModel(defaults: defaults)
        XCTAssertFalse(restored.sortsFavoritesFirst)
        XCTAssertTrue(restored.toggleSortsFavoritesFirst())
        XCTAssertEqual(restored.orderedPresets.first, .mono)
        defaults.removePersistentDomain(forName: suite)
    }
}
