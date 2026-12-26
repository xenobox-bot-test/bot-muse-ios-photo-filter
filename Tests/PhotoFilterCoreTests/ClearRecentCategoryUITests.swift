import XCTest
@testable import PhotoFilterCore
@MainActor final class ClearRecentCategoryUITests: XCTestCase {
    func testClearRecentForUI() {
        let defaults = UserDefaults(suiteName: "ClearRecentCategoryUITests")!
        defaults.removePersistentDomain(forName: "ClearRecentCategoryUITests")
        let model = RecentPresetModel(defaults: defaults, storageKey: "audit")
        model.record(.oak); model.record(.vivid)
        model.clearRecent(in: .tree)
        XCTAssertEqual(model.recent, [.vivid])
    }
}
