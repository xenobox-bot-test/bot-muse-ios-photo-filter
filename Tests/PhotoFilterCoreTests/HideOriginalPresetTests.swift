import XCTest
@testable import PhotoFilterCore

@MainActor
final class HideOriginalPresetTests: XCTestCase {
    func testToggleHidesOriginalPersistsAndClearFiltersRestores() {
        let defaults = UserDefaults(suiteName: "HideOriginalPresetTests.toggle")!
        defaults.removePersistentDomain(forName: "HideOriginalPresetTests.toggle")
        let model = FavoritePresetModel(defaults: defaults, storageKey: "hide-original")
        XCTAssertTrue(model.visiblePresets.contains(.original))
        XCTAssertTrue(model.toggleHidesOriginalPreset())
        XCTAssertFalse(model.visiblePresets.contains(.original))
        XCTAssertEqual(model.visiblePresets.count, FilterPreset.allCases.count - 1)
        XCTAssertEqual(model.hidesOriginalPresetButtonTitle, "✓ 원본 숨김")
        let restored = FavoritePresetModel(defaults: defaults, storageKey: "hide-original")
        XCTAssertTrue(restored.hidesOriginalPreset)
        XCTAssertTrue(restored.clearFilters())
        XCTAssertFalse(restored.hidesOriginalPreset)
        XCTAssertTrue(restored.visiblePresets.contains(.original))
    }

    func testHiddenOriginalSearchShowsEmptyMessageAndCorruptedValueFallsBack() {
        let defaults = UserDefaults(suiteName: "HideOriginalPresetTests.corrupted")!
        defaults.removePersistentDomain(forName: "HideOriginalPresetTests.corrupted")
        defaults.set("yes", forKey: "hide-original-hides-original-preset")
        let model = FavoritePresetModel(defaults: defaults, storageKey: "hide-original")
        XCTAssertFalse(model.hidesOriginalPreset)
        model.toggleHidesOriginalPreset()
        model.setSearchText(FilterPreset.original.displayName)
        XCTAssertTrue(model.visiblePresets.isEmpty)
        XCTAssertEqual(model.emptySearchMessage, "검색 결과가 없어요")
    }
}
