import XCTest
@testable import PhotoFilterCore
final class TreeFilterNameTests: XCTestCase { func testTreeFilterNamesAreDistinct(){let names=[FilterPreset.maple,.birch,.cedar,.willow,.cherry,.apricot,.plum,.peach,.pear,.apple,.fig,.olive].map(\.displayName);XCTAssertEqual(Set(names).count,names.count)} }
