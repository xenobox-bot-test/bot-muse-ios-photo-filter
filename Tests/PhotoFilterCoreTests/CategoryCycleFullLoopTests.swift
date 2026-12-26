import XCTest
@testable import PhotoFilterCore
@MainActor final class CategoryCycleFullLoopTests: XCTestCase {
    func testFullLoop() {
        let model = FavoritePresetModel(defaults: UserDefaults(suiteName: "loop-\(UUID().uuidString)")!, storageKey: "loop")
        for _ in 0..<6 { _ = model.cycleCategory() }
        XCTAssertNil(model.selectedCategory)
    }
}
