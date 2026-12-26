import XCTest
@testable import PhotoFilterCore
@MainActor final class RecentCategoryNamesShortTests: XCTestCase {
    func testShortRecentNames() {
        let defaults = UserDefaults(suiteName: "RecentCategoryNamesShortTests")!
        defaults.removePersistentDomain(forName: "RecentCategoryNamesShortTests")
        let model = RecentPresetModel(defaults: defaults, storageKey: "audit")
        XCTAssertTrue(model.recentNamesShort(in: .tree).isEmpty)
        model.record(.oak)
        XCTAssertEqual(model.recentNamesShort(in: .tree), "참나무")
    }
}
