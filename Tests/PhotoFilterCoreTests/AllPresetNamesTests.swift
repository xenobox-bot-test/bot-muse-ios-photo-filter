import XCTest
@testable import PhotoFilterCore
final class AllPresetNamesTests: XCTestCase { func testAllNamesDistinct(){let n=FilterPreset.allCases.map(\.displayName);XCTAssertEqual(Set(n).count,n.count);XCTAssertTrue(n.allSatisfy{!$0.isEmpty})} }
