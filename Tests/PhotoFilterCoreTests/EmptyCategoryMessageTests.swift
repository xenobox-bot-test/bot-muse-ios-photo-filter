import XCTest
@testable import PhotoFilterCore
@MainActor final class EmptyCategoryMessageTests: XCTestCase {
    func testEmptyCategoryMessageWhenFavoritesOnlyHasNoMatch() {
        let defaults = UserDefaults(suiteName: "EmptyCategoryMessageTests")!
        defaults.removePersistentDomain(forName: "EmptyCategoryMessageTests")
        let model = FavoritePresetModel(defaults: defaults, storageKey: "audit")
        model.toggle(.oak); model.setCategory(.basic); model.toggleFavoritesOnly()
        XCTAssertEqual(model.emptyCategoryMessage, "이 카테고리에 보이는 필터가 없어요")
        model.setCategory(.tree)
        XCTAssertEqual(model.emptyCategoryMessage, "")
    }
}
