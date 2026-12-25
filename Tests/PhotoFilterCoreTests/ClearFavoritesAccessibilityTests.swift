import XCTest
@testable import PhotoFilterCore

@MainActor
final class ClearFavoritesAccessibilityTests: XCTestCase {
    func testClearAllAccessibilityText() {
        let defaults = UserDefaults(suiteName: "clear-favorites-accessibility")!
        defaults.removePersistentDomain(forName: "clear-favorites-accessibility")
        let model = FavoritePresetModel(defaults: defaults)
        XCTAssertEqual(model.clearAllAccessibilityText, "즐겨찾기 모두 지우기, 지울 항목이 없어요")
        _ = model.toggle(.vivid)
        XCTAssertEqual(model.clearAllAccessibilityText, "즐겨찾기 모두 지우기, 1개")
    }
}
