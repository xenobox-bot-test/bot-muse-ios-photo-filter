import XCTest
@testable import PhotoFilterCore
@MainActor final class CategoryAllPersistenceTests: XCTestCase {
    func testAllPersists() {
        let defaults = UserDefaults(suiteName: "allp-\(UUID().uuidString)")!
        let model = FavoritePresetModel(defaults: defaults, storageKey: "allp")
        _ = model.setCategory(.mood); _ = model.setCategory(nil)
        XCTAssertNil(FavoritePresetModel(defaults: defaults, storageKey: "allp").selectedCategory)
    }
}
