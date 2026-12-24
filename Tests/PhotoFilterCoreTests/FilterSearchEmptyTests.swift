import XCTest
@testable import PhotoFilterCore

@MainActor
final class FilterSearchEmptyTests: XCTestCase {
    func testEmptySearchMessageShowsWhenNoPresetMatches() {
        let suite = "filter-search-empty-tests-\(UUID().uuidString)"
        let defaults = UserDefaults(suiteName: suite)!
        let model = FavoritePresetModel(defaults: defaults, storageKey: "favorites")
        XCTAssertEqual(model.emptySearchMessage, "")
        model.setSearchText("없는필터")
        XCTAssertEqual(model.emptySearchMessage, "검색 결과가 없어요")
        model.setSearchText("따뜻")
        XCTAssertEqual(model.emptySearchMessage, "")
        defaults.removePersistentDomain(forName: suite)
    }
}
