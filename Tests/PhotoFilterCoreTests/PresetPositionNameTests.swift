import XCTest
@testable import PhotoFilterCore
final class PresetPositionNameTests: XCTestCase {
    func testNameAndPosition() { XCTAssertEqual(FilterPreset.vivid.positionInCategoryText, "기본 2/3") }
}
