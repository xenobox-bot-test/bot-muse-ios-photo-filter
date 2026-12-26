import XCTest
@testable import PhotoFilterCore
final class PresetPositionUITests: XCTestCase {
    func testPosition() { XCTAssertTrue(FilterPreset.vivid.positionInCategoryText.contains("기본")) }
}
