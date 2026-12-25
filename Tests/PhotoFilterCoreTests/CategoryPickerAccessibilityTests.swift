import XCTest
@testable import PhotoFilterCore
@MainActor final class CategoryPickerAccessibilityTests: XCTestCase {
    func testCategoryPickerAccessibilityText() {
        let defaults = UserDefaults(suiteName: "CategoryPickerAccessibilityTests")!
        defaults.removePersistentDomain(forName: "CategoryPickerAccessibilityTests")
        let model = FavoritePresetModel(defaults: defaults, storageKey: "audit")
        XCTAssertEqual(model.categoryPickerAccessibilityText, "필터 카테고리, 전체 선택됨")
        model.setCategory(.nature)
        XCTAssertEqual(model.categoryPickerAccessibilityText, "필터 카테고리, 자연 선택됨")
    }
}
