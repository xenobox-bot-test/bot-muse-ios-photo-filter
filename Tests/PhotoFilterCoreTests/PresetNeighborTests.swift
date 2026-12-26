import XCTest
@testable import PhotoFilterCore
final class PresetNeighborTests: XCTestCase {
    func testNeighborsStayInCategory() {
        for preset in FilterPreset.allCases {
            XCTAssertEqual(preset.nextInCategory?.category, preset.category)
            XCTAssertEqual(preset.previousInCategory?.category, preset.category)
        }
    }
}
