import XCTest
@testable import PhotoFilterCore
@MainActor final class FilterCategorySelectionTests: XCTestCase {
    func testCategorySelectionPersistsAndFilters() {
        let defaults = UserDefaults(suiteName: "FilterCategorySelectionTests")!
        defaults.removePersistentDomain(forName: "FilterCategorySelectionTests")
        let model = FavoritePresetModel(defaults: defaults, storageKey: "audit")
        model.setCategory(.tree)
        XCTAssertTrue(model.visiblePresets.allSatisfy { $0.category == .tree })
        XCTAssertEqual(FavoritePresetModel(defaults: defaults, storageKey: "audit").selectedCategory, .tree)
        model.setCategory(nil)
        XCTAssertEqual(model.visiblePresets.count, FilterPreset.allCases.count)
    }
}
