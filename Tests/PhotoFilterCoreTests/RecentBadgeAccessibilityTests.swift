import XCTest
@testable import PhotoFilterCore
@MainActor final class RecentBadgeAccessibilityTests: XCTestCase {
    func testRecentAccessibilityBadge() {
        let defaults = UserDefaults(suiteName: "RecentBadgeAccessibilityTests")!
        defaults.removePersistentDomain(forName: "RecentBadgeAccessibilityTests")
        let model = RecentPresetModel(defaults: defaults, storageKey: "audit")
        XCTAssertEqual(model.accessibilityText(for: .oak), "최근 사용 필터 [나무] 참나무")
    }
}
