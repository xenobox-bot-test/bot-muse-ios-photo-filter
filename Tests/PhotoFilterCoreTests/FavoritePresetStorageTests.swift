import XCTest
@testable import PhotoFilterCore

@MainActor
final class FavoritePresetStorageTests: XCTestCase {
    func testFavoritesSurviveReloadAndIgnoreUnknownValues() {
        let suite = "favorite-preset-tests-\(UUID().uuidString)"
        let defaults = UserDefaults(suiteName: suite)!
        defaults.set(["cinematic", "unknown"], forKey: "favorites")
        let model = FavoritePresetModel(defaults: defaults, storageKey: "favorites")
        XCTAssertEqual(model.favorites, [.cinematic])
        XCTAssertTrue(model.toggle(.warm))
        let reloaded = FavoritePresetModel(defaults: defaults, storageKey: "favorites")
        XCTAssertEqual(reloaded.favorites, [.cinematic, .warm])
        defaults.removePersistentDomain(forName: suite)
    }
}
