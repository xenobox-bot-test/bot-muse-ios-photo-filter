import XCTest
@testable import PhotoFilterCore

@MainActor
final class FavoritesOnlyPersistenceTests: XCTestCase {
    func testFavoritesOnlyModePersistsAcrossModels() {
        let suite = "FavoritesOnlyPersistenceTests-\(UUID().uuidString)"
        let defaults = UserDefaults(suiteName: suite)!
        defaults.removePersistentDomain(forName: suite)
        let model = FavoritePresetModel(defaults: defaults)
        XCTAssertFalse(model.showsFavoritesOnly)
        model.toggle(.vivid)
        XCTAssertTrue(model.toggleFavoritesOnly())
        let restored = FavoritePresetModel(defaults: defaults)
        XCTAssertTrue(restored.showsFavoritesOnly)
        XCTAssertEqual(restored.visiblePresets, [.vivid])
        XCTAssertFalse(restored.toggleFavoritesOnly())
        XCTAssertFalse(FavoritePresetModel(defaults: defaults).showsFavoritesOnly)
        defaults.removePersistentDomain(forName: suite)
    }

    func testCorruptedFavoritesOnlyValueFallsBackToAllFilters() {
        let suite = "FavoritesOnlyPersistenceTests-\(UUID().uuidString)"
        let defaults = UserDefaults(suiteName: suite)!
        defaults.removePersistentDomain(forName: suite)
        defaults.set("yes", forKey: "favorite-presets-shows-favorites-only")
        let model = FavoritePresetModel(defaults: defaults)
        XCTAssertFalse(model.showsFavoritesOnly)
        XCTAssertEqual(model.visiblePresets.count, FilterPreset.allCases.count)
        defaults.removePersistentDomain(forName: suite)
    }

    func testRestoredFavoritesOnlyWithNoFavoritesShowsRecoveryMessage() {
        let suite = "FavoritesOnlyPersistenceTests-\(UUID().uuidString)"
        let defaults = UserDefaults(suiteName: suite)!
        defaults.removePersistentDomain(forName: suite)
        defaults.set(true, forKey: "favorite-presets-shows-favorites-only")
        let model = FavoritePresetModel(defaults: defaults)
        XCTAssertTrue(model.visiblePresets.isEmpty)
        XCTAssertEqual(model.emptyFavoritesMessage, "즐겨찾기한 필터가 없어요")
        XCTAssertFalse(model.toggleFavoritesOnly())
        XCTAssertEqual(model.visiblePresets.count, FilterPreset.allCases.count)
        defaults.removePersistentDomain(forName: suite)
    }
}
