import XCTest
@testable import PhotoFilterCore
final class FieldFilterTests: XCTestCase { func testField(){XCTAssertEqual(FilterPreset.field.displayName,"들판"); XCTAssertFalse(FilterPreset.field.settings.isIdentity)} }
