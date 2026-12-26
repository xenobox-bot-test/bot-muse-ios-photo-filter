import XCTest
@testable import PhotoFilterCore
@MainActor final class RecentCategoryShareTests: XCTestCase {
    func testSharePercent() {
        let defaults = UserDefaults(suiteName: "RecentCategoryShareTests")!
        defaults.removePersistentDomain(forName: "RecentCategoryShareTests")
        let model = RecentPresetModel(defaults: defaults, storageKey: "audit", limit: 10)
        XCTAssertEqual(model.recentSharePercent(in: .tree), 0)
        model.record(.oak)
        model.record(.vivid)
        XCTAssertEqual(model.recentSharePercent(in: .tree), 50)
    }
}
