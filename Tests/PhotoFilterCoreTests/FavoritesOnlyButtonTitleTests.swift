import XCTest
@testable import PhotoFilterCore

@MainActor
final class FavoritesOnlyButtonTitleTests: XCTestCase {
    func testFavoritesOnlyButtonMarksActiveState() {
        let suite = "FavoritesOnlyButtonTitleTests-\(UUID().uuidString)"
        let defaults = UserDefaults(suiteName: suite)!
        defaults.removePersistentDomain(forName: suite)
        let model = FavoritePresetModel(defaults: defaults)
        XCTAssertEqual(model.favoritesOnlyButtonTitle, "즐겨찾기만 보기")
        model.toggle(.vivid)
        XCTAssertTrue(model.toggleFavoritesOnly())
        XCTAssertEqual(model.favoritesOnlyButtonTitle, "✓ 즐겨찾기만 보기 1개")
        XCTAssertFalse(model.toggleFavoritesOnly())
        XCTAssertEqual(model.favoritesOnlyButtonTitle, "즐겨찾기만 보기 1개")
        defaults.removePersistentDomain(forName: suite)
    }
}
