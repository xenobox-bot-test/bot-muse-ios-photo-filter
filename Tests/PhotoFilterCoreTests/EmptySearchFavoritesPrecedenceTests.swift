import XCTest
@testable import PhotoFilterCore

@MainActor
final class EmptySearchFavoritesPrecedenceTests: XCTestCase {
    func testEmptyFavoritesMessageWinsOverEmptySearch() {
        let defaults = UserDefaults(suiteName: "EmptySearchFavoritesPrecedenceTests")!
        defaults.removePersistentDomain(forName: "EmptySearchFavoritesPrecedenceTests")
        let model = FavoritePresetModel(defaults: defaults)
        model.toggleFavoritesOnly()
        model.setSearchText("선명")
        XCTAssertEqual(model.emptyFavoritesMessage, "즐겨찾기한 필터가 없어요")
        XCTAssertEqual(model.emptySearchMessage, "")
    }
}
