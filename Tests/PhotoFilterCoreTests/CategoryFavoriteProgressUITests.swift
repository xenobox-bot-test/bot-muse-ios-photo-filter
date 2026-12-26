import XCTest
@testable import PhotoFilterCore
@MainActor final class CategoryFavoriteProgressUITests: XCTestCase {
    func testProgressTextForUI() {
        let defaults = UserDefaults(suiteName: "CategoryFavoriteProgressUITests")!
        defaults.removePersistentDomain(forName: "CategoryFavoriteProgressUITests")
        let model = FavoritePresetModel(defaults: defaults, storageKey: "audit")
        model.toggle(.oak)
        XCTAssertTrue(model.favoriteProgressText(in: .tree).hasPrefix("나무 즐겨찾기 1/"))
    }
}
