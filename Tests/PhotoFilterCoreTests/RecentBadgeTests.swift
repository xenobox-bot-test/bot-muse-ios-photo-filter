import XCTest
@testable import PhotoFilterCore
@MainActor final class RecentBadgeTests: XCTestCase {
    func testRecentTitleBadge() {
        let defaults = UserDefaults(suiteName: "RecentBadgeTests")!
        defaults.removePersistentDomain(forName: "RecentBadgeTests")
        let model = RecentPresetModel(defaults: defaults, storageKey: "audit")
        XCTAssertEqual(model.buttonTitle(for: .oak, isCurrent: false), "[나무] 참나무")
    }
}
