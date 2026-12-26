import XCTest
@testable import PhotoFilterCore

@MainActor
final class RecentPresetCheckmarkTests: XCTestCase {
    func testRecentPresetButtonTitleMarksCurrentPreset() {
        let defaults = UserDefaults(suiteName: "RecentPresetCheckmarkTests")!
        defaults.removePersistentDomain(forName: "RecentPresetCheckmarkTests")
        let model = RecentPresetModel(defaults: defaults)
        XCTAssertEqual(model.buttonTitle(for: .vivid, isCurrent: true), "✓ [기본] 선명하게")
        XCTAssertEqual(model.buttonTitle(for: .vivid, isCurrent: false), "[기본] 선명하게")
    }
}
