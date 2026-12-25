import XCTest
@testable import PhotoFilterCore

@MainActor
final class ClearSearchTitleTrimTests: XCTestCase {
    func testClearSearchTitleTrimsQuery() {
        let suite = "ClearSearchTitleTrimTests-\(UUID().uuidString)"
        let defaults = UserDefaults(suiteName: suite)!
        defaults.removePersistentDomain(forName: suite)
        let model = FavoritePresetModel(defaults: defaults)
        model.setSearchText("  노을\n")
        XCTAssertEqual(model.clearSearchButtonTitle, "'노을' 검색 지우기")
        model.setSearchText("   ")
        XCTAssertEqual(model.clearSearchButtonTitle, "검색 지우기")
        defaults.removePersistentDomain(forName: suite)
    }
}
