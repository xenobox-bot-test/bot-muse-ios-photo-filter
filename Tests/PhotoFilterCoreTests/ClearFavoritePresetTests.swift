import XCTest
@testable import PhotoFilterCore

@MainActor
final class ClearFavoritePresetTests: XCTestCase {
    func testClearAllRemovesStoredFavorites() {
        let suite = "clear-favorite-tests-\(UUID().uuidString)"
        let defaults = UserDefaults(suiteName: suite)!
        let model = FavoritePresetModel(defaults: defaults, storageKey: "favorites")
        model.toggle(.warm)
        model.toggle(.mono)
        XCTAssertEqual(model.clearAll(), 2)
        XCTAssertTrue(model.favorites.isEmpty)
        XCTAssertEqual(model.clearAll(), 0)
        XCTAssertTrue(FavoritePresetModel(defaults: defaults, storageKey: "favorites").favorites.isEmpty)
        defaults.removePersistentDomain(forName: suite)
    }
}
