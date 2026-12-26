import XCTest
@testable import PhotoFilterCore
@MainActor final class BadgeAccessibilityTests: XCTestCase {
    func testAccessibilityIncludesCategory() {
        let defaults = UserDefaults(suiteName: "BadgeAccessibilityTests")!
        defaults.removePersistentDomain(forName: "BadgeAccessibilityTests")
        let model = FavoritePresetModel(defaults: defaults, storageKey: "audit")
        XCTAssertEqual(model.accessibilityText(for: .oak), "필터 [나무] 참나무")
    }
}
