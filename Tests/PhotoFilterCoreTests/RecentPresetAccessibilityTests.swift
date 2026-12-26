import XCTest
@testable import PhotoFilterCore

@MainActor
final class RecentPresetAccessibilityTests: XCTestCase {
    func testRecentPresetAccessibilityText() {
        let defaults = UserDefaults(suiteName: "RecentPresetAccessibilityTests")!
        defaults.removePersistentDomain(forName: "RecentPresetAccessibilityTests")
        let model = RecentPresetModel(defaults: defaults)
        model.record(.vivid)
        XCTAssertEqual(model.accessibilityText(for: .vivid), "최근 사용 필터 [기본] 선명하게")
    }
}
