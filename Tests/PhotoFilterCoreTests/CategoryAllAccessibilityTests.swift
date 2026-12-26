import XCTest
@testable import PhotoFilterCore
final class CategoryAllAccessibilityTests: XCTestCase { func testCount() { XCTAssertEqual(FilterCategory.allCases.flatMap(\.presets).count, FilterPreset.allCases.count) } }
