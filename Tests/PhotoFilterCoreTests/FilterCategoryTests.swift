import XCTest
@testable import PhotoFilterCore
final class FilterCategoryTests: XCTestCase {
    func testEveryPresetInExactlyOneCategory() {
        let grouped = FilterCategory.allCases.flatMap(\.presets)
        XCTAssertEqual(grouped.count, FilterPreset.allCases.count)
        XCTAssertEqual(Set(grouped), Set(FilterPreset.allCases))
        XCTAssertTrue(FilterCategory.allCases.allSatisfy { !$0.presets.isEmpty && !$0.displayName.isEmpty })
    }
    func testKnownCategories() {
        XCTAssertEqual(FilterPreset.original.category, .basic)
        XCTAssertEqual(FilterPreset.cinematic.category, .mood)
        XCTAssertEqual(FilterPreset.city.category, .place)
        XCTAssertEqual(FilterPreset.oak.category, .tree)
        XCTAssertEqual(FilterPreset.waterfall.category, .nature)
    }
}
