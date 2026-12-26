import XCTest
@testable import PhotoFilterCore
final class CategoryRandomAccessibilityTests: XCTestCase {
    func testCountPositive() { XCTAssertGreaterThan(FilterCategory.basic.presets.count, 0) }
}
