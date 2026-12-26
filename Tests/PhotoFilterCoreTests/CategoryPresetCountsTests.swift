import XCTest
@testable import PhotoFilterCore
@MainActor final class CategoryPresetCountsTests: XCTestCase {
    func testCategoryCountsCoverAllPresets() {
        let defaults = UserDefaults(suiteName: "CategoryPresetCountsTests")!
        defaults.removePersistentDomain(forName: "CategoryPresetCountsTests")
        let model = FavoritePresetModel(defaults: defaults, storageKey: "audit")
        XCTAssertEqual(model.totalCategoryPresetCount, FilterPreset.allCases.count)
    }
}
