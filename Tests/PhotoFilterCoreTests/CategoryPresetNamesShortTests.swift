import XCTest
@testable import PhotoFilterCore
final class CategoryPresetNamesShortTests: XCTestCase {
    func testShortNames() {
        XCTAssertTrue(FilterCategory.tree.presetNamesShortText.contains("외"))
        XCTAssertEqual(FilterCategory.basic.presetNamesShortText, "원본, 선명하게, 흑백")
    }
}
