import XCTest
@testable import PhotoFilterCore
final class RecommendedIntensityVisibilityTests: XCTestCase {
    func testRecommendedDiffersFromFull() { XCTAssertNotEqual(FilterPreset.oak.recommendedIntensity, 1) }
}
