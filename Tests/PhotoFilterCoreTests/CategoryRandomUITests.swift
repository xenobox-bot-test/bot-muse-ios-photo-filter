import XCTest
@testable import PhotoFilterCore
final class CategoryRandomUITests: XCTestCase {
    func testRandomInCategory() {
        let preset = FilterCategory.tree.randomPreset(excluding: .oak)
        XCTAssertNotNil(preset)
        XCTAssertEqual(preset?.category, .tree)
        XCTAssertNotEqual(preset, .oak)
    }
}
