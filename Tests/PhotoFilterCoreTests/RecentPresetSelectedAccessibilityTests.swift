import XCTest
@testable import PhotoFilterCore

@MainActor
final class RecentPresetSelectedAccessibilityTests: XCTestCase {
    func testRecentPresetAccessibilityTextNamesCurrentSelection() {
        let defaults = UserDefaults(suiteName: "RecentPresetSelectedAccessibilityTests")!
        defaults.removePersistentDomain(forName: "RecentPresetSelectedAccessibilityTests")
        let model = RecentPresetModel(defaults: defaults)
        XCTAssertEqual(model.accessibilityText(for: .vivid, isCurrent: true), "최근 사용 필터 [기본] 선명하게, 현재 선택됨")
        XCTAssertEqual(model.accessibilityText(for: .vivid, isCurrent: false), "최근 사용 필터 [기본] 선명하게")
    }
}
