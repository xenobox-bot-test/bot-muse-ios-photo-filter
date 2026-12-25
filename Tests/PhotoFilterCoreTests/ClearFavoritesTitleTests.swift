import XCTest
@testable import PhotoFilterCore

@MainActor
final class ClearFavoritesTitleTests: XCTestCase {
    func testClearFavoritesButtonShowsCount() {
        let suite = "ClearFavoritesTitleTests-\(UUID().uuidString)"
        let defaults = UserDefaults(suiteName: suite)!
        defaults.removePersistentDomain(forName: suite)
        let model = FavoritePresetModel(defaults: defaults)
        XCTAssertEqual(model.clearAllButtonTitle, "즐겨찾기 모두 지우기")
        model.toggle(.vivid)
        model.toggle(.mono)
        XCTAssertEqual(model.clearAllButtonTitle, "즐겨찾기 2개 모두 지우기")
        defaults.removePersistentDomain(forName: suite)
    }
}
