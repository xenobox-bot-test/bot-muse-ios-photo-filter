import XCTest
@testable import PhotoFilterCore

@MainActor
final class RandomPresetTests: XCTestCase {
    func testRandomPresetExcludesCurrentAndRespectsSearch() {
        let defaults = UserDefaults(suiteName: "RandomPresetTests")!
        defaults.removePersistentDomain(forName: "RandomPresetTests")
        let model = FavoritePresetModel(defaults: defaults)
        var generator = SeededGenerator(state: 42)
        for _ in 0..<50 {
            XCTAssertNotEqual(model.randomPreset(excluding: .mono, using: &generator), .mono)
        }
        model.setSearchText("별")
        XCTAssertEqual(model.randomPreset(excluding: nil, using: &generator), .star)
        XCTAssertNil(model.randomPreset(excluding: .star, using: &generator))
    }
}

private struct SeededGenerator: RandomNumberGenerator {
    var state: UInt64
    mutating func next() -> UInt64 {
        state = state &* 6364136223846793005 &+ 1442695040888963407
        return state
    }
}
