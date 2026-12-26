import XCTest
@testable import PhotoFilterCore
@MainActor final class CategoryFavoriteProgressTests: XCTestCase {
    func testProgressText() {
        let defaults = UserDefaults(suiteName: "CategoryFavoriteProgressTests")!
        defaults.removePersistentDomain(forName: "CategoryFavoriteProgressTests")
        let model = FavoritePresetModel(defaults: defaults, storageKey: "audit")
        model.toggle(.oak)
        XCTAssertTrue(model.favoriteProgressText(in: .tree).hasPrefix("나무 즐겨찾기 1/"))
    }
}
