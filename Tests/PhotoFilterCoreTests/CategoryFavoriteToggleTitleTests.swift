import XCTest
@testable import PhotoFilterCore
@MainActor final class CategoryFavoriteToggleTitleTests: XCTestCase {
    func testTitleFollowsState() {
        let defaults = UserDefaults(suiteName: "CategoryFavoriteToggleTitleTests")!
        defaults.removePersistentDomain(forName: "CategoryFavoriteToggleTitleTests")
        let model = FavoritePresetModel(defaults: defaults, storageKey: "audit")
        XCTAssertEqual(model.toggleAllFavoritesTitle(in: .basic), "기본 모두 즐겨찾기")
        model.favoriteAll(in: .basic)
        XCTAssertEqual(model.toggleAllFavoritesTitle(in: .basic), "기본 즐겨찾기 모두 해제")
    }
}
