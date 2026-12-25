import XCTest
@testable import PhotoFilterCore
final class MountainFilterTests: XCTestCase { func testFilter(){XCTAssertEqual(FilterPreset.mountain.displayName,"산")} }
