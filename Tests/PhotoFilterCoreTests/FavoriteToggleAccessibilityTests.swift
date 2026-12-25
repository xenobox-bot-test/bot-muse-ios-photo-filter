import XCTest
@testable import PhotoFilterCore

@MainActor
final class FavoriteToggleAccessibilityTests: XCTestCase {
    func testFavoriteToggleAccessibilityTextNamesPreset() {
        let defaults = UserDefaults(suiteName: "FavoriteToggleAccessibilityTests")!
        defaults.removePersistentDomain(forName: "FavoriteToggleAccessibilityTests")
        let model = FavoritePresetModel(defaults: defaults)
        XCTAssertEqual(model.favoriteToggleAccessibilityText(for: .vivid), "선명하게 즐겨찾기 추가")
        model.toggle(.vivid)
        XCTAssertEqual(model.favoriteToggleAccessibilityText(for: .vivid), "선명하게 즐겨찾기 해제")
    }
}
