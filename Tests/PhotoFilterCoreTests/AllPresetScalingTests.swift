import XCTest
@testable import PhotoFilterCore
final class AllPresetScalingTests: XCTestCase { func testScalingBounds(){for p in FilterPreset.allCases{XCTAssertTrue(p.settings.scaled(by:0).isIdentity);XCTAssertEqual(p.settings.scaled(by:1),p.settings);XCTAssertTrue(p.settings.scaled(by:.nan).isIdentity)}} }
