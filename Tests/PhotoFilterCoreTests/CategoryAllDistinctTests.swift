import XCTest
@testable import PhotoFilterCore
final class CategoryAllDistinctTests: XCTestCase {
    func testDistinct() {
        let all = FilterCategory.allCases.flatMap(\.presets)
        XCTAssertEqual(Set(all).count, all.count)
    }
}
