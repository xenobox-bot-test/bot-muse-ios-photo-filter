import XCTest
@testable import PhotoFilterCore
final class CategoryPositionAllCasesTests: XCTestCase {
    func testAllCases() {
        XCTAssertEqual(FilterCategory.allCases.map(\.positionText), ["기본 1/5", "분위기 2/5", "자연 3/5", "장소 4/5", "나무 5/5"])
    }
}
