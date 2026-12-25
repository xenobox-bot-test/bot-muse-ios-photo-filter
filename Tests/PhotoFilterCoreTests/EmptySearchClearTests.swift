import XCTest
@testable import PhotoFilterCore

@MainActor
final class EmptySearchClearTests: XCTestCase {
    func testClearingEmptySearchRestoresFilters() {
        let defaults = UserDefaults(suiteName: "EmptySearchClearTests")!
        defaults.removePersistentDomain(forName: "EmptySearchClearTests")
        let model = FavoritePresetModel(defaults: defaults)
        model.setSearchText("없는필터")
        XCTAssertEqual(model.emptySearchMessage, "검색 결과가 없어요")
        XCTAssertTrue(model.clearSearch())
        XCTAssertEqual(model.emptySearchMessage, "")
        XCTAssertFalse(model.visiblePresets.isEmpty)
    }
}
