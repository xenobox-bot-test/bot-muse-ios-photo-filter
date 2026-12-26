import XCTest
@testable import PhotoFilterCore
@MainActor final class SearchLastPresetTests: XCTestCase {
    func testSearchLastPresetName() {
        let defaults = UserDefaults(suiteName: "slp-\(UUID().uuidString)")!
        let model = FavoritePresetModel(defaults: defaults, storageKey: "slp")
        _ = model.setSearchText(FilterPreset.allCases[0].displayName)
        XCTAssertTrue(model.visiblePresets.contains(FilterPreset.allCases[0]))
    }
}
