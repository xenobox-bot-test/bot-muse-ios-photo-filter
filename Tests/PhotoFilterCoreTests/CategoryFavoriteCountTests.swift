import XCTest
@testable import PhotoFilterCore
@MainActor final class CategoryFavoriteCountTests: XCTestCase {
    func testFavoriteCountPerCategory() {
        let defaults = UserDefaults(suiteName: "CategoryFavoriteCountTests")!
        defaults.removePersistentDomain(forName: "CategoryFavoriteCountTests")
        let model = FavoritePresetModel(defaults: defaults, storageKey: "audit")
        model.toggle(.oak); model.toggle(.pine); model.toggle(.city)
        XCTAssertEqual(model.favoriteCount(in: .tree), 2)
        XCTAssertEqual(model.favoriteCount(in: .place), 1)
        XCTAssertEqual(model.favoriteCount(in: .basic), 0)
    }
}
