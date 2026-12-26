import XCTest
@testable import PhotoFilterCore
@MainActor final class CategoryAllButtonTests: XCTestCase {
    func testShowAll() {
        let model = FavoritePresetModel(defaults: UserDefaults(suiteName: "all-\(UUID().uuidString)")!, storageKey: "all")
        _ = model.setCategory(.tree)
        XCTAssertEqual(model.setCategory(nil), nil)
        XCTAssertNil(model.selectedCategory)
    }
}
