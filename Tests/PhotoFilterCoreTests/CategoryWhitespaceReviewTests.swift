import XCTest
@testable import PhotoFilterCore
@MainActor final class CategoryWhitespaceReviewTests: XCTestCase {
    func testWhitespaceSearchKeepsCategoryScope() {
        let defaults = UserDefaults(suiteName: "CategoryWhitespaceReviewTests")!
        defaults.removePersistentDomain(forName: "CategoryWhitespaceReviewTests")
        let model = FavoritePresetModel(defaults: defaults, storageKey: "audit")
        model.setCategory(.basic)
        model.setSearchText("   ")
        XCTAssertEqual(model.visiblePresets.count, 3)
        XCTAssertEqual(model.emptySearchMessage, "")
    }
}
