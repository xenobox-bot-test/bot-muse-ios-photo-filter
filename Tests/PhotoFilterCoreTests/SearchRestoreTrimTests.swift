import XCTest
@testable import PhotoFilterCore
@MainActor final class SearchRestoreTrimTests: XCTestCase {
    func testRestoreTrim() {
        let defaults = UserDefaults(suiteName: "srt-\(UUID().uuidString)")!
        defaults.set("  oak  ", forKey: "srt-search-text")
        XCTAssertEqual(FavoritePresetModel(defaults: defaults, storageKey: "srt").searchText, "oak")
    }
}
