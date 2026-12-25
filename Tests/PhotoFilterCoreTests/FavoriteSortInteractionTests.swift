import XCTest
@testable import PhotoFilterCore

@MainActor
final class FavoriteSortInteractionTests: XCTestCase {
    func testSortOffKeepsSearchAndFavoritesOnlyInDefaultOrder() {
        let suite = "FavoriteSortInteractionTests-\(UUID().uuidString)"
        let defaults = UserDefaults(suiteName: suite)!
        defaults.removePersistentDomain(forName: suite)
        let model = FavoritePresetModel(defaults: defaults)
        model.toggle(.mono)
        model.toggle(.vivid)
        model.toggleSortsFavoritesFirst()
        XCTAssertEqual(Array(model.visiblePresets.prefix(3)), [.original, .vivid, .mono])
        model.toggleFavoritesOnly()
        XCTAssertEqual(model.visiblePresets, [.vivid, .mono])
        model.setSearchText("흑")
        XCTAssertEqual(model.visiblePresets, [.mono])
        model.clearSearch()
        model.toggleFavoritesOnly()
        model.toggleSortsFavoritesFirst()
        XCTAssertEqual(Array(model.visiblePresets.prefix(2)), [.vivid, .mono])
        defaults.removePersistentDomain(forName: suite)
    }
}
