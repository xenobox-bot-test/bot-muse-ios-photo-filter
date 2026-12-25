import XCTest
@testable import PhotoFilterCore

@MainActor
final class FavoriteSortOrderStorageTests: XCTestCase {
    func testCorruptedSortValueFallsBackToFavoritesFirst() {
        let suite = "FavoriteSortOrderStorageTests-\(UUID().uuidString)"
        let defaults = UserDefaults(suiteName: suite)!
        defaults.removePersistentDomain(forName: suite)
        defaults.set("not-a-bool", forKey: "favorite-presets-sorts-favorites-first")
        let model = FavoritePresetModel(defaults: defaults)
        XCTAssertTrue(model.sortsFavoritesFirst)
        defaults.removePersistentDomain(forName: suite)
    }

    func testSortPreferenceIsScopedToStorageKey() {
        let suite = "FavoriteSortOrderStorageTests-\(UUID().uuidString)"
        let defaults = UserDefaults(suiteName: suite)!
        defaults.removePersistentDomain(forName: suite)
        let first = FavoritePresetModel(defaults: defaults, storageKey: "first-favorites")
        let second = FavoritePresetModel(defaults: defaults, storageKey: "second-favorites")
        XCTAssertFalse(first.toggleSortsFavoritesFirst())
        XCTAssertTrue(second.sortsFavoritesFirst)
        XCTAssertFalse(FavoritePresetModel(defaults: defaults, storageKey: "first-favorites").sortsFavoritesFirst)
        XCTAssertTrue(FavoritePresetModel(defaults: defaults, storageKey: "second-favorites").sortsFavoritesFirst)
        defaults.removePersistentDomain(forName: suite)
    }
}
