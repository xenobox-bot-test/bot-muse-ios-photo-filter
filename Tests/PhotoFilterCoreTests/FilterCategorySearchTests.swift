import XCTest
@testable import PhotoFilterCore
@MainActor final class FilterCategorySearchTests: XCTestCase {
    func testSearchMatchesCategoryName() {
        let defaults = UserDefaults(suiteName: "FilterCategorySearchTests")!
        defaults.removePersistentDomain(forName: "FilterCategorySearchTests")
        let model = FavoritePresetModel(defaults: defaults, storageKey: "audit")
        model.setSearchText("나무")
        XCTAssertFalse(model.visiblePresets.isEmpty)
        XCTAssertTrue(model.visiblePresets.allSatisfy { $0.category == .tree })
    }
}
