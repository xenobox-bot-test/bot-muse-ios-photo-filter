import XCTest
@testable import PhotoFilterCore

@MainActor
final class FavoritesOnlyTests: XCTestCase {
    func testFavoritesOnlyShowsFavoritePresets() {
        let suite = "favorites-only-tests-\(UUID().uuidString)"
        let defaults = UserDefaults(suiteName: suite)!
        let model = FavoritePresetModel(defaults: defaults, storageKey: "favorites")
        model.toggle(.warm)
        XCTAssertTrue(model.toggleFavoritesOnly())
        XCTAssertEqual(model.visiblePresets, [.warm])
        XCTAssertFalse(model.toggleFavoritesOnly())
        XCTAssertEqual(model.visiblePresets.count, FilterPreset.allCases.count)
        defaults.removePersistentDomain(forName: suite)
    }
}
