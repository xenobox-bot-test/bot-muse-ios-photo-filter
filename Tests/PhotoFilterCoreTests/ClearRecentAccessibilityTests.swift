import XCTest
@testable import PhotoFilterCore

@MainActor
final class ClearRecentAccessibilityTests: XCTestCase {
    func testClearAccessibilityText() {
        let defaults = UserDefaults(suiteName: "clear-recent-accessibility")!
        defaults.removePersistentDomain(forName: "clear-recent-accessibility")
        let model = RecentPresetModel(defaults: defaults)
        XCTAssertEqual(model.clearAccessibilityText, "최근 기록 지우기, 지울 항목이 없어요")
        _ = model.record(.vivid)
        XCTAssertEqual(model.clearAccessibilityText, "최근 기록 지우기, 1개")
    }
}
