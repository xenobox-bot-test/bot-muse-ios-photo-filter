import XCTest
@testable import PhotoFilterCore
@MainActor final class CorruptedCategoryTests: XCTestCase {
    func testCorruptedStoredCategoryFallsBackToAll() {
        let defaults = UserDefaults(suiteName: "CorruptedCategoryTests")!
        defaults.removePersistentDomain(forName: "CorruptedCategoryTests")
        defaults.set("unknown", forKey: "audit-category")
        let model = FavoritePresetModel(defaults: defaults, storageKey: "audit")
        XCTAssertNil(model.selectedCategory)
        XCTAssertEqual(model.visiblePresets.count, FilterPreset.allCases.count)
    }
}
