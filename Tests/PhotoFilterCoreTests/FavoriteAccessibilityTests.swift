import XCTest
@testable import PhotoFilterCore

@MainActor
final class FavoriteAccessibilityTests: XCTestCase {
    func testFavoriteAccessibilityText() {
        let defaults = UserDefaults(suiteName: "favorite-accessibility")!
        defaults.removePersistentDomain(forName: "favorite-accessibility")
        let model = FavoritePresetModel(defaults: defaults)
        XCTAssertEqual(model.accessibilityText(for: .vivid), "필터 [기본] 선명하게")
        _ = model.toggle(.vivid)
        XCTAssertEqual(model.accessibilityText(for: .vivid), "즐겨찾기 필터 [기본] 선명하게")
    }
}
