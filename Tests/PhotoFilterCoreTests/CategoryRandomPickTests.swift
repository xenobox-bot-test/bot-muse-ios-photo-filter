import XCTest
@testable import PhotoFilterCore
final class CategoryRandomPickTests: XCTestCase {
    func testRandomPresetStaysInCategory() {
        for _ in 0..<20 {
            XCTAssertEqual(FilterCategory.tree.randomPreset(excluding: .oak)?.category, .tree)
            XCTAssertNotEqual(FilterCategory.tree.randomPreset(excluding: .oak), .oak)
        }
    }
}
