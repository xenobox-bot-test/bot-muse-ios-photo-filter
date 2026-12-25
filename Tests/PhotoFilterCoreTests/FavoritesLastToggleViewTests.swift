import XCTest
@testable import PhotoFilterCore

@MainActor
final class FavoritesLastToggleViewTests: XCTestCase {
    func testRemovingLastFavoriteLeavesFavoritesOnlyViewAndPersists() {
        let suite = "FavoritesLastToggleViewTests-\(UUID().uuidString)"
        let defaults = UserDefaults(suiteName: suite)!
        defaults.removePersistentDomain(forName: suite)
        let model = FavoritePresetModel(defaults: defaults)
        model.toggle(.vivid)
        XCTAssertTrue(model.toggleFavoritesOnly())
        XCTAssertFalse(model.toggle(.vivid))
        XCTAssertFalse(model.showsFavoritesOnly)
        XCTAssertEqual(model.visiblePresets.count, FilterPreset.allCases.count)
        XCTAssertFalse(FavoritePresetModel(defaults: defaults).showsFavoritesOnly)
        defaults.removePersistentDomain(forName: suite)
    }

    func testRemovingOneOfSeveralFavoritesKeepsFavoritesOnlyView() {
        let suite = "FavoritesLastToggleViewTests-\(UUID().uuidString)"
        let defaults = UserDefaults(suiteName: suite)!
        defaults.removePersistentDomain(forName: suite)
        let model = FavoritePresetModel(defaults: defaults)
        model.toggle(.vivid)
        model.toggle(.mono)
        XCTAssertTrue(model.toggleFavoritesOnly())
        XCTAssertFalse(model.toggle(.vivid))
        XCTAssertTrue(model.showsFavoritesOnly)
        XCTAssertEqual(model.visiblePresets, [.mono])
        defaults.removePersistentDomain(forName: suite)
    }
}
