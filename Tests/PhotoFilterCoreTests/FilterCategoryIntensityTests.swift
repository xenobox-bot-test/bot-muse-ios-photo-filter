import XCTest
@testable import PhotoFilterCore
final class FilterCategoryIntensityTests: XCTestCase {
    func testRecommendedIntensityWithinBounds() {
        for category in FilterCategory.allCases {
            XCTAssertTrue((0...1).contains(category.recommendedIntensity))
        }
        XCTAssertEqual(FilterPreset.original.recommendedIntensity, 1)
        XCTAssertEqual(FilterPreset.oak.recommendedIntensity, 0.75)
    }
}
