import XCTest
@testable import PhotoFilterCore
@MainActor final class SearchHintTruncateTests: XCTestCase {
    func testHintIsShortForLargeCategory() {
        let defaults = UserDefaults(suiteName: "SearchHintTruncateTests")!
        defaults.removePersistentDomain(forName: "SearchHintTruncateTests")
        let model = FavoritePresetModel(defaults: defaults, storageKey: "audit")
        model.setCategory(.tree)
        XCTAssertLessThan(model.categorySearchHintText.count, 40)
    }
}
