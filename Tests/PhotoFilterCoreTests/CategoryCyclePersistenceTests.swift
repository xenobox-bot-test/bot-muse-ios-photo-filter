import XCTest
@testable import PhotoFilterCore
@MainActor final class CategoryCyclePersistenceTests: XCTestCase {
    func testBackwardPersists() {
        let defaults = UserDefaults(suiteName: "persist-\(UUID().uuidString)")!
        let model = FavoritePresetModel(defaults: defaults, storageKey: "persist")
        _ = model.cycleCategoryBackward()
        let reloaded = FavoritePresetModel(defaults: defaults, storageKey: "persist")
        XCTAssertEqual(reloaded.selectedCategory, .tree)
    }
}
