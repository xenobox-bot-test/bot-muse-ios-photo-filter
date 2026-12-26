import XCTest
@testable import PhotoFilterCore
final class CategoryEdgeUITests: XCTestCase {
    func testEdgePresets() {
        XCTAssertEqual(FilterCategory.basic.firstPreset, .original)
        XCTAssertEqual(FilterCategory.basic.lastPreset, .mono)
    }
}
