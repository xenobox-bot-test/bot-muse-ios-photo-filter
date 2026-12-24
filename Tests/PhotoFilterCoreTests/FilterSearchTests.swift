import XCTest
@testable import PhotoFilterCore

@MainActor
final class FilterSearchTests: XCTestCase {
    func testSearchFiltersByDisplayNameAndRawValue() {
        let suite = "filter-search-tests-\(UUID().uuidString)"
        let defaults = UserDefaults(suiteName: suite)!
        let model = FavoritePresetModel(defaults: defaults, storageKey: "favorites")
        model.setSearchText("따뜻")
        XCTAssertEqual(model.visiblePresets, [.warm])
        model.setSearchText("CINE")
        XCTAssertEqual(model.visiblePresets, [.cinematic])
        model.setSearchText(String(repeating: "가", count: 50))
        XCTAssertEqual(model.searchText.count, 40)
        defaults.removePersistentDomain(forName: suite)
    }
}
