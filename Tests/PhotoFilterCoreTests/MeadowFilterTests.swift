import XCTest
@testable import PhotoFilterCore
final class MeadowFilterTests: XCTestCase { func testMeadow(){XCTAssertFalse(FilterPreset.meadow.settings.isIdentity)} }
