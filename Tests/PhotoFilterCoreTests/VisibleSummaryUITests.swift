import XCTest
@testable import PhotoFilterCore
@MainActor final class VisibleSummaryUITests: XCTestCase {
    func testVisibleSummaryForUI() {
        let defaults = UserDefaults(suiteName: "VisibleSummaryUITests")!
        defaults.removePersistentDomain(forName: "VisibleSummaryUITests")
        let model = FavoritePresetModel(defaults: defaults, storageKey: "audit")
        model.setCategory(.tree)
        XCTAssertTrue(model.visibleCategorySummaryText.contains("보이는 필터"))
    }
}
