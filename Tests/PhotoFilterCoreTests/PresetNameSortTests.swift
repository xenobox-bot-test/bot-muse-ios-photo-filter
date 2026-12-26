import XCTest
@testable import PhotoFilterCore

@MainActor
final class PresetNameSortTests: XCTestCase {
    private func makeModel(_ name: String) -> (FavoritePresetModel, UserDefaults) {
        let defaults = UserDefaults(suiteName: name)!
        defaults.removePersistentDomain(forName: name)
        return (FavoritePresetModel(defaults: defaults, storageKey: "sort"), defaults)
    }

    func testCycleSortsByNameAndPersists() {
        let (model, defaults) = makeModel("PresetNameSortTests.cycle")
        XCTAssertEqual(model.sortMode, .recommended)
        XCTAssertEqual(model.cycleSortMode(), .nameAscending)
        let names = model.visiblePresets.map(\.displayName)
        XCTAssertEqual(names, names.sorted { $0.localizedCompare($1) == .orderedAscending })
        XCTAssertEqual(FavoritePresetModel(defaults: defaults, storageKey: "sort").sortMode, .nameAscending)
        XCTAssertEqual(model.cycleSortMode(), .nameDescending)
        XCTAssertEqual(model.visiblePresets.map(\.displayName), Array(names.reversed()))
        XCTAssertEqual(model.cycleSortMode(), .recommended)
    }

    func testFavoritesStayFirstWithinNameSort() {
        let (model, _) = makeModel("PresetNameSortTests.favorites")
        let favorite = FilterPreset.allCases.max { $0.displayName.localizedCompare($1.displayName) == .orderedAscending }!
        model.toggle(favorite)
        model.cycleSortMode()
        XCTAssertEqual(model.visiblePresets.first, favorite)
        let rest = Array(model.visiblePresets.dropFirst()).map(\.displayName)
        XCTAssertEqual(rest, rest.sorted { $0.localizedCompare($1) == .orderedAscending })
    }

    func testCorruptedStoredSortModeFallsBackToRecommended() {
        let defaults = UserDefaults(suiteName: "PresetNameSortTests.corrupted")!
        defaults.removePersistentDomain(forName: "PresetNameSortTests.corrupted")
        defaults.set("sideways", forKey: "sort-sort-mode")
        let model = FavoritePresetModel(defaults: defaults, storageKey: "sort")
        XCTAssertEqual(model.sortMode, .recommended)
        XCTAssertEqual(model.sortModeButtonTitle, "정렬 추천 순서")
        XCTAssertTrue(model.sortModeAccessibilityText.contains("이름순"))
    }
}
