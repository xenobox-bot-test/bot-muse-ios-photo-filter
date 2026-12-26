import XCTest
@testable import PhotoFilterCore
@MainActor final class CategoryToggleButtonTests: XCTestCase {
    func testToggleButtonTitleAndAction() {
        let defaults = UserDefaults(suiteName: "CategoryToggleButtonTests")!
        defaults.removePersistentDomain(forName: "CategoryToggleButtonTests")
        let model = FavoritePresetModel(defaults: defaults, storageKey: "audit")
        XCTAssertEqual(model.toggleAllFavoritesTitle(in: .basic), "기본 모두 즐겨찾기")
        model.toggleAllFavorites(in: .basic)
        XCTAssertTrue(model.areAllFavorites(in: .basic))
        XCTAssertEqual(model.toggleAllFavoritesTitle(in: .basic), "기본 즐겨찾기 모두 해제")
    }
}
