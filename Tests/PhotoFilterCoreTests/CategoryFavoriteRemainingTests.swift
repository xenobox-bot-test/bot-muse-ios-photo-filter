import XCTest
@testable import PhotoFilterCore
@MainActor final class CategoryFavoriteRemainingTests: XCTestCase {
    func testRemainingCount() {
        let defaults = UserDefaults(suiteName: "CategoryFavoriteRemainingTests")!
        defaults.removePersistentDomain(forName: "CategoryFavoriteRemainingTests")
        let model = FavoritePresetModel(defaults: defaults, storageKey: "audit")
        let before = model.favoriteRemainingCount(in: .basic)
        model.toggle(.vivid)
        XCTAssertEqual(model.favoriteRemainingCount(in: .basic), before - 1)
    }
}
