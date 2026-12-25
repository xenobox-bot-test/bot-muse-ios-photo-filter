import XCTest
@testable import PhotoFilterCore

@MainActor
final class FilterSearchPersistenceTests: XCTestCase {
    func testSearchTextPersistsAndClearSaves() {
        let suite = "FilterSearchPersistenceTests-\(UUID().uuidString)"
        let defaults = UserDefaults(suiteName: suite)!
        defaults.removePersistentDomain(forName: suite)
        let model = FavoritePresetModel(defaults: defaults)
        model.setSearchText("노을")
        let restored = FavoritePresetModel(defaults: defaults)
        XCTAssertEqual(restored.searchText, "노을")
        XCTAssertEqual(restored.visiblePresets, [.sunset])
        XCTAssertTrue(restored.clearSearch())
        XCTAssertEqual(FavoritePresetModel(defaults: defaults).searchText, "")
        defaults.removePersistentDomain(forName: suite)
    }

    func testStoredSearchTextIsBoundedOnRestore() {
        let suite = "FilterSearchPersistenceTests-\(UUID().uuidString)"
        let defaults = UserDefaults(suiteName: suite)!
        defaults.removePersistentDomain(forName: suite)
        defaults.set(String(repeating: "a", count: 60), forKey: "favorite-presets-search-text")
        XCTAssertEqual(FavoritePresetModel(defaults: defaults).searchText.count, 40)
        defaults.removePersistentDomain(forName: suite)
    }
}
