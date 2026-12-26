import XCTest
@testable import PhotoFilterCore
final class CategoryEdgeCheckmarkTests: XCTestCase {
    func testEdgesDistinct() { XCTAssertNotEqual(FilterCategory.basic.firstPreset, FilterCategory.basic.lastPreset) }
}
