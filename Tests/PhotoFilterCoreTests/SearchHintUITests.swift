import XCTest
@testable import PhotoFilterCore
@MainActor final class SearchHintUITests: XCTestCase {
    func testSearchHintForUI() {
        let defaults = UserDefaults(suiteName: "SearchHintUITests")!
        defaults.removePersistentDomain(forName: "SearchHintUITests")
        let model = FavoritePresetModel(defaults: defaults, storageKey: "audit")
        XCTAssertEqual(model.categorySearchHintText, "필터 이름으로 검색")
        model.setCategory(.tree)
        XCTAssertTrue(model.categorySearchHintText.contains("중에서 검색"))
        XCTAssertLessThan(model.categorySearchHintText.count, 40)
    }
}
