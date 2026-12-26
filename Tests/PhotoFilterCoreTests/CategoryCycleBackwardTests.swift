import XCTest
@testable import PhotoFilterCore
@MainActor final class CategoryCycleBackwardTests: XCTestCase {
    func testBackward() {
        let model = FavoritePresetModel(defaults: UserDefaults(suiteName: "backward-\(UUID().uuidString)")!, storageKey: "backward")
        XCTAssertEqual(model.cycleCategoryBackward(), .tree)
        XCTAssertEqual(model.cycleCategoryBackward(), .place)
    }
}
