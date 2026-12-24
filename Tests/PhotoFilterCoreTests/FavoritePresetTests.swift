import XCTest
@testable import PhotoFilterCore

@MainActor
final class FavoritePresetTests: XCTestCase {
    func testFavoritesMoveToFrontAndToggleOff() {
        let model = FavoritePresetModel()
        XCTAssertTrue(model.toggle(.cinematic))
        XCTAssertTrue(model.isFavorite(.cinematic))
        XCTAssertEqual(model.orderedPresets.first, .cinematic)
        XCTAssertFalse(model.toggle(.cinematic))
        XCTAssertEqual(model.orderedPresets, FilterPreset.allCases)
    }
}
