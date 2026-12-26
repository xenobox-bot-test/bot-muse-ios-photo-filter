import XCTest
@testable import PhotoFilterCore
@MainActor final class CategoryFavoriteNamesTests: XCTestCase {
    func testFavoriteNames() {
        let defaults = UserDefaults(suiteName: "CategoryFavoriteNamesTests")!
        defaults.removePersistentDomain(forName: "CategoryFavoriteNamesTests")
        let model = FavoritePresetModel(defaults: defaults, storageKey: "audit")
        model.toggle(.oak)
        XCTAssertEqual(model.favoriteNames(in: .tree), "참나무")
    }
}
