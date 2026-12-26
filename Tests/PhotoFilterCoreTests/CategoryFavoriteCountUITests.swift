import XCTest
@testable import PhotoFilterCore
@MainActor final class CategoryFavoriteCountUITests: XCTestCase {
    func testFavoriteCountUpdatesAfterToggle() {
        let defaults = UserDefaults(suiteName: "CategoryFavoriteCountUITests")!
        defaults.removePersistentDomain(forName: "CategoryFavoriteCountUITests")
        let model = FavoritePresetModel(defaults: defaults, storageKey: "audit")
        XCTAssertEqual(model.favoriteCount(in: .tree), 0)
        model.toggle(.oak)
        XCTAssertEqual(model.favoriteCount(in: .tree), 1)
        model.toggle(.oak)
        XCTAssertEqual(model.favoriteCount(in: .tree), 0)
    }
}
