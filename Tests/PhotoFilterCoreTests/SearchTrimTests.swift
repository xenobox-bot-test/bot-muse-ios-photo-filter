import XCTest
@testable import PhotoFilterCore
@MainActor final class SearchTrimTests: XCTestCase {
    func testTrim() {
        let defaults = UserDefaults(suiteName: "st-\(UUID().uuidString)")!
        let model = FavoritePresetModel(defaults: defaults, storageKey: "st")
        XCTAssertEqual(model.setSearchText("  oak  "), "oak")
    }
}
