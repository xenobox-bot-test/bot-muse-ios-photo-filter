import XCTest
@testable import PhotoFilterCore
@MainActor final class RecentMostUsedCategoryTests: XCTestCase {
    func testMostUsedCategory() {
        let defaults = UserDefaults(suiteName: "RecentMostUsedCategoryTests")!
        defaults.removePersistentDomain(forName: "RecentMostUsedCategoryTests")
        let model = RecentPresetModel(defaults: defaults, storageKey: "audit", limit: 10)
        model.record(.oak)
        model.record(.maple)
        model.record(.vivid)
        XCTAssertEqual(model.mostUsedRecentCategory, .tree)
    }
}
