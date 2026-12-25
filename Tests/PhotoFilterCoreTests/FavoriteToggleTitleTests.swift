import XCTest
@testable import PhotoFilterCore

@MainActor
final class FavoriteToggleTitleTests: XCTestCase {
    func testFavoriteToggleTitleShowsStarState() {
        let defaults = UserDefaults(suiteName: "FavoriteToggleTitleTests")!
        defaults.removePersistentDomain(forName: "FavoriteToggleTitleTests")
        let model = FavoritePresetModel(defaults: defaults)
        XCTAssertEqual(model.favoriteToggleTitle(for: .vivid), "☆ 즐겨찾기")
        model.toggle(.vivid)
        XCTAssertEqual(model.favoriteToggleTitle(for: .vivid), "★ 즐겨찾기 해제")
    }
}
