import XCTest
@testable import PhotoFilterCore
@MainActor final class CategoryCycleRoundTripTests: XCTestCase {
    func testRoundTrip() {
        let model = FavoritePresetModel(defaults: UserDefaults(suiteName: "round-\(UUID().uuidString)")!, storageKey: "round")
        _ = model.cycleCategory(); _ = model.cycleCategoryBackward()
        XCTAssertNil(model.selectedCategory)
    }
}
