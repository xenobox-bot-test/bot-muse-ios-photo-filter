import XCTest
@testable import PhotoFilterCore
@MainActor final class CategorySearchHintTests: XCTestCase {
    func testHintFollowsCategory() {
        let defaults = UserDefaults(suiteName: "CategorySearchHintTests")!
        defaults.removePersistentDomain(forName: "CategorySearchHintTests")
        let model = FavoritePresetModel(defaults: defaults, storageKey: "audit")
        XCTAssertEqual(model.categorySearchHintText, "필터 이름으로 검색")
        model.setCategory(.tree)
        XCTAssertTrue(model.categorySearchHintText.contains("중에서 검색"))
        XCTAssertLessThan(model.categorySearchHintText.count, 40)
    }
}
