import XCTest
@testable import PhotoFilterCore
@MainActor final class RecentMostUsedUITests: XCTestCase {
    func testMostUsedForUI() {
        let defaults = UserDefaults(suiteName: "RecentMostUsedUITests")!
        defaults.removePersistentDomain(forName: "RecentMostUsedUITests")
        let model = RecentPresetModel(defaults: defaults, storageKey: "audit", limit: 10)
        model.record(.oak)
        model.record(.maple)
        XCTAssertEqual(model.mostUsedRecentCategory, .tree)
    }
}
