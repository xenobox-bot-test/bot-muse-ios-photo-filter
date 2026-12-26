import XCTest
@testable import PhotoFilterCore
@MainActor final class CategoryCycleBackwardLoopTests: XCTestCase {
    func testBackwardLoop() {
        let model = FavoritePresetModel(defaults: UserDefaults(suiteName: "bloop-\(UUID().uuidString)")!, storageKey: "bloop")
        for _ in 0..<6 { _ = model.cycleCategoryBackward() }
        XCTAssertNil(model.selectedCategory)
    }
}
