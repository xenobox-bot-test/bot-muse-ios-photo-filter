import XCTest
@testable import PhotoFilterCore

@MainActor
final class ClearFilterSearchTests: XCTestCase {
    func testClearSearchRestoresAllPresets() {
        let suite = "clear-filter-search-tests-\(UUID().uuidString)"
        let defaults = UserDefaults(suiteName: suite)!
        let model = FavoritePresetModel(defaults: defaults, storageKey: "favorites")
        model.setSearchText("따뜻")
        XCTAssertEqual(model.visiblePresets, [.warm])
        XCTAssertTrue(model.clearSearch())
        XCTAssertEqual(model.visiblePresets.count, FilterPreset.allCases.count)
        XCTAssertFalse(model.clearSearch())
        defaults.removePersistentDomain(forName: suite)
    }
}
