import XCTest
@testable import PhotoFilterCore
@MainActor final class CategorySortReviewTests: XCTestCase {
    func testFavoritesFirstWithinCategory() {
        let defaults = UserDefaults(suiteName: "CategorySortReviewTests")!
        defaults.removePersistentDomain(forName: "CategorySortReviewTests")
        let model = FavoritePresetModel(defaults: defaults, storageKey: "audit")
        model.toggle(.olive)
        model.setCategory(.tree)
        XCTAssertEqual(model.visiblePresets.first, .olive)
        XCTAssertTrue(model.visiblePresets.allSatisfy { $0.category == .tree })
    }
}
