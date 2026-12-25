import XCTest
@testable import PhotoFilterCore
final class DuskFilterTests: XCTestCase { func testDusk(){XCTAssertEqual(FilterPreset.dusk.displayName,"황혼");XCTAssertFalse(FilterPreset.dusk.settings.isIdentity)} }
