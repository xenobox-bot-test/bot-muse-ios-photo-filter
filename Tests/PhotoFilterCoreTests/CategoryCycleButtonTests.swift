import XCTest
@testable import PhotoFilterCore
@MainActor final class CategoryCycleButtonTests: XCTestCase {
    func testCycleUpdatesAccessibilityText() {
        let defaults = UserDefaults(suiteName: "CategoryCycleButtonTests")!
        defaults.removePersistentDomain(forName: "CategoryCycleButtonTests")
        let model = FavoritePresetModel(defaults: defaults, storageKey: "audit")
        model.cycleCategory()
        XCTAssertEqual(model.categoryPickerAccessibilityText, "필터 카테고리, 기본 선택됨")
    }
}
