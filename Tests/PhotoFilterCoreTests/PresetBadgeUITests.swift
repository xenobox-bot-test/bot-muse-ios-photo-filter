import XCTest
@testable import PhotoFilterCore
final class PresetBadgeUITests: XCTestCase {
    func testBadgeForUI() { XCTAssertEqual(FilterPreset.vivid.categoryBadgeText, "[기본] 선명하게") }
}
