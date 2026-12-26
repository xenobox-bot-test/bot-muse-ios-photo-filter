import XCTest
@testable import PhotoFilterCore
@MainActor final class FavoriteNamesUITests: XCTestCase {
    func testFavoriteNamesForUI() {
        let defaults = UserDefaults(suiteName: "FavoriteNamesUITests")!
        defaults.removePersistentDomain(forName: "FavoriteNamesUITests")
        let model = FavoritePresetModel(defaults: defaults, storageKey: "audit")
        XCTAssertTrue(model.favoriteNames(in: .tree).isEmpty)
        model.toggle(.oak)
        XCTAssertEqual(model.favoriteNames(in: .tree), "참나무")
    }
}
