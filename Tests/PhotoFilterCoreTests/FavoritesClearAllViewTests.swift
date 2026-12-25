import XCTest
@testable import PhotoFilterCore

@MainActor
final class FavoritesClearAllViewTests: XCTestCase {
    func testClearingAllFavoritesReturnsToAllFiltersAndPersists() {
        let suite = "FavoritesClearAllViewTests-\(UUID().uuidString)"
        let defaults = UserDefaults(suiteName: suite)!
        defaults.removePersistentDomain(forName: suite)
        let model = FavoritePresetModel(defaults: defaults)
        model.toggle(.vivid)
        XCTAssertTrue(model.toggleFavoritesOnly())
        XCTAssertEqual(model.visiblePresets, [.vivid])
        XCTAssertEqual(model.clearAll(), 1)
        XCTAssertFalse(model.showsFavoritesOnly)
        XCTAssertEqual(model.visiblePresets.count, FilterPreset.allCases.count)
        XCTAssertFalse(FavoritePresetModel(defaults: defaults).showsFavoritesOnly)
        defaults.removePersistentDomain(forName: suite)
    }

    func testClearingEmptyFavoritesKeepsCurrentView() {
        let suite = "FavoritesClearAllViewTests-\(UUID().uuidString)"
        let defaults = UserDefaults(suiteName: suite)!
        defaults.removePersistentDomain(forName: suite)
        defaults.set(true, forKey: "favorite-presets-shows-favorites-only")
        let model = FavoritePresetModel(defaults: defaults)
        XCTAssertEqual(model.clearAll(), 0)
        XCTAssertTrue(model.showsFavoritesOnly)
        defaults.removePersistentDomain(forName: suite)
    }
}
