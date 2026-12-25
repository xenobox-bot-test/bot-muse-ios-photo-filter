import XCTest
@testable import PhotoFilterCore

@MainActor
final class SearchAccessibilityTests: XCTestCase {
    func testSearchAccessibilityText() {
        let defaults = UserDefaults(suiteName: "search-accessibility")!
        defaults.removePersistentDomain(forName: "search-accessibility")
        let model = FavoritePresetModel(defaults: defaults)
        XCTAssertEqual(model.searchAccessibilityText, "필터 검색, 입력 없음")
        _ = model.setSearchText("선명하게")
        XCTAssertEqual(model.searchAccessibilityText, "필터 검색, 선명하게")
    }
}
