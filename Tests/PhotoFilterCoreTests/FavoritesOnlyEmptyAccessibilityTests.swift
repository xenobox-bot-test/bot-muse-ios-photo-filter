import XCTest
@testable import PhotoFilterCore

@MainActor
final class FavoritesOnlyEmptyAccessibilityTests: XCTestCase {
    func testEmptyFavoritesOnlyAccessibilityText() {
        let defaults = UserDefaults(suiteName: "favorites-only-empty-accessibility")!
        defaults.removePersistentDomain(forName: "favorites-only-empty-accessibility")
        let model = FavoritePresetModel(defaults: defaults)
        _ = model.toggleFavoritesOnly()
        XCTAssertEqual(model.favoritesOnlyAccessibilityText, "전체 필터 보기, 지금은 즐겨찾기가 없어요")
        _ = model.toggle(.vivid)
        XCTAssertEqual(model.favoritesOnlyAccessibilityText, "전체 필터 보기, 지금은 즐겨찾기만 보여요")
        _ = model.clearAll()
        XCTAssertEqual(model.favoritesOnlyAccessibilityText, "즐겨찾기만 보기, 지금은 전체 필터를 보여요")
    }
}
