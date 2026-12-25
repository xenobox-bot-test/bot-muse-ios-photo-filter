import XCTest
@testable import PhotoFilterCore
@MainActor final class CategoryRandomTests: XCTestCase {
    func testRandomPresetStaysInCategory() {
        let defaults = UserDefaults(suiteName: "CategoryRandomTests")!
        defaults.removePersistentDomain(forName: "CategoryRandomTests")
        let model = FavoritePresetModel(defaults: defaults, storageKey: "audit")
        model.setCategory(.place)
        var generator = SystemRandomNumberGenerator()
        for _ in 0..<20 {
            XCTAssertEqual(model.randomPreset(excluding: nil, using: &generator)?.category, .place)
        }
    }
}
