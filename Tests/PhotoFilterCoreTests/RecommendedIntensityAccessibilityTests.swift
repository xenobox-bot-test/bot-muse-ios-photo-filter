import XCTest
@testable import PhotoFilterCore
final class RecommendedIntensityAccessibilityTests: XCTestCase {
    func testBasicTitle() { XCTAssertEqual(FilterPreset.vivid.recommendedIntensityTitle, "추천 강도 100% 적용") }
}
