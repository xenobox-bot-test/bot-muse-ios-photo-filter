import XCTest
@testable import PhotoFilterCore
@MainActor final class CategorySearchScopeTests: XCTestCase {
    func testSearchScopeFollowsCategory() {
        let defaults = UserDefaults(suiteName: "CategorySearchScopeTests")!
        defaults.removePersistentDomain(forName: "CategorySearchScopeTests")
        let model = FavoritePresetModel(defaults: defaults, storageKey: "audit")
        XCTAssertEqual(model.searchScopeText, "전체에서 검색")
        model.setCategory(.tree)
        XCTAssertEqual(model.searchScopeText, "나무 안에서 검색")
    }
}
