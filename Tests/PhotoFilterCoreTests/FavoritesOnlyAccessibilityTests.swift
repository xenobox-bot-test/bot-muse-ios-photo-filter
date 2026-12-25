import XCTest
@testable import PhotoFilterCore

@MainActor
final class FavoritesOnlyAccessibilityTests: XCTestCase {
    func testFavoritesOnlyAccessibilityText() {
        let defaults = UserDefaults(suiteName: "favorites-only-accessibility")!
        defaults.removePersistentDomain(forName: "favorites-only-accessibility")
        let model = FavoritePresetModel(defaults: defaults)
        XCTAssertEqual(model.favoritesOnlyAccessibilityText, "즐겨찾기만 보기, 지금은 전체 필터를 보여요")
        _ = model.toggleFavoritesOnly()
        XCTAssertEqual(model.favoritesOnlyAccessibilityText, "전체 필터 보기, 지금은 즐겨찾기만 보여요")
    }
}
