import XCTest
@testable import PhotoFilterCore

@MainActor
final class RecentAccessibilityTests: XCTestCase {
    func testRecentAccessibilityText() {
        let defaults = UserDefaults(suiteName: "recent-accessibility")!
        defaults.removePersistentDomain(forName: "recent-accessibility")
        let model = RecentPresetModel(defaults: defaults)
        XCTAssertEqual(model.accessibilityText(for: .vivid), "최근 사용 필터 [기본] 선명하게")
    }
}
