import XCTest
@testable import PhotoFilterCore
@MainActor final class FilterCategoryButtonTests: XCTestCase {
    func testCategoryButtonTitlesMarkSelection() {
        let defaults = UserDefaults(suiteName: "FilterCategoryButtonTests")!
        defaults.removePersistentDomain(forName: "FilterCategoryButtonTests")
        let model = FavoritePresetModel(defaults: defaults, storageKey: "audit")
        XCTAssertEqual(model.categoryButtonTitle(for: nil), "✓ 전체")
        model.setCategory(.nature)
        XCTAssertEqual(model.categoryButtonTitle(for: .nature), "✓ 자연")
        XCTAssertEqual(model.categoryButtonTitle(for: nil), "전체")
    }
}
