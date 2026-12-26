import XCTest
@testable import PhotoFilterCore
@MainActor final class CategoryFavoriteNamesShortTests: XCTestCase {
    func testShortFavoriteNames() {
        let defaults = UserDefaults(suiteName: "CategoryFavoriteNamesShortTests")!
        defaults.removePersistentDomain(forName: "CategoryFavoriteNamesShortTests")
        let model = FavoritePresetModel(defaults: defaults, storageKey: "audit")
        XCTAssertTrue(model.favoriteNamesShort(in: .tree).isEmpty)
        model.toggle(.oak)
        XCTAssertEqual(model.favoriteNamesShort(in: .tree), "참나무")
    }
}
