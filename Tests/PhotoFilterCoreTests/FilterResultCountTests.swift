import XCTest
@testable import PhotoFilterCore

@MainActor
final class FilterResultCountTests: XCTestCase {
    func testResultCountTextFollowsSearch() {
        let defaults = UserDefaults(suiteName: "FilterResultCountTests")!
        defaults.removePersistentDomain(forName: "FilterResultCountTests")
        let model = FavoritePresetModel(defaults: defaults)
        model.setSearchText("선명")
        XCTAssertEqual(model.resultCountText, "필터 1개")
        model.setSearchText("없는필터")
        XCTAssertEqual(model.resultCountText, "필터 0개")
    }
}
