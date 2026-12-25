import XCTest
@testable import PhotoFilterCore

@MainActor
final class ClearSearchTitleTests: XCTestCase {
    func testClearSearchButtonShowsQuery() {
        let suite = "ClearSearchTitleTests-\(UUID().uuidString)"
        let defaults = UserDefaults(suiteName: suite)!
        defaults.removePersistentDomain(forName: suite)
        let model = FavoritePresetModel(defaults: defaults)
        XCTAssertEqual(model.clearSearchButtonTitle, "검색 지우기")
        model.setSearchText("노을")
        XCTAssertEqual(model.clearSearchButtonTitle, "'노을' 검색 지우기")
        defaults.removePersistentDomain(forName: suite)
    }
}
