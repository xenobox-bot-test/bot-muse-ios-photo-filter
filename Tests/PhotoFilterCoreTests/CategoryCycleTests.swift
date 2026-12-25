import XCTest
@testable import PhotoFilterCore
@MainActor final class CategoryCycleTests: XCTestCase {
    func testCycleCategoryWrapsToAll() {
        let defaults = UserDefaults(suiteName: "CategoryCycleTests")!
        defaults.removePersistentDomain(forName: "CategoryCycleTests")
        let model = FavoritePresetModel(defaults: defaults, storageKey: "audit")
        XCTAssertEqual(model.cycleCategory(), .basic)
        model.setCategory(.tree)
        XCTAssertNil(model.cycleCategory())
    }
}
