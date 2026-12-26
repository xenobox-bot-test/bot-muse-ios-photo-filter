import XCTest
@testable import PhotoFilterCore
@MainActor final class ClearWhitespaceSearchTests: XCTestCase {
    func testClearWhitespace() {
        let defaults = UserDefaults(suiteName: "cws-\(UUID().uuidString)")!
        defaults.set("   ", forKey: "cws-search-text")
        let model = FavoritePresetModel(defaults: defaults, storageKey: "cws")
        XCTAssertFalse(model.clearSearch())
        XCTAssertEqual(model.searchText, "")
    }
}
