import XCTest
@testable import PhotoFilterCore
@MainActor final class SearchAccessibilityTrimTests: XCTestCase {
    func testTrim() {
        let defaults = UserDefaults(suiteName: "sat-\(UUID().uuidString)")!
        defaults.set("   ", forKey: "sat-search-text")
        XCTAssertEqual(FavoritePresetModel(defaults: defaults, storageKey: "sat").searchAccessibilityText, "필터 검색, 입력 없음")
    }
}
