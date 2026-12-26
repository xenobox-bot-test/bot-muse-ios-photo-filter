import XCTest
@testable import PhotoFilterCore
final class RecommendedIntensityTitleTests: XCTestCase {
    func testTitle() { XCTAssertEqual(FilterPreset.oak.recommendedIntensityTitle, "추천 강도 75% 적용") }
}
