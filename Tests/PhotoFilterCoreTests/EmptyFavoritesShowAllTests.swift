import XCTest
@testable import PhotoFilterCore

@MainActor
final class EmptyFavoritesShowAllTests: XCTestCase {
    func testShowingAllFromEmptyFavoritesRestoresFilters() {
        let defaults = UserDefaults(suiteName: "EmptyFavoritesShowAllTests")!
        defaults.removePersistentDomain(forName: "EmptyFavoritesShowAllTests")
        let model = FavoritePresetModel(defaults: defaults)
        model.toggleFavoritesOnly()
        XCTAssertEqual(model.emptyFavoritesMessage, "즐겨찾기한 필터가 없어요")
        XCTAssertFalse(model.toggleFavoritesOnly())
        XCTAssertEqual(model.emptyFavoritesMessage, "")
        XCTAssertFalse(model.visiblePresets.isEmpty)
    }
}
