import XCTest
@testable import PhotoFilterCore
final class TreeFilterSettingsTests: XCTestCase { func testTreeFiltersAreNotIdentity(){for preset in [FilterPreset.maple,.birch,.cedar,.willow,.cherry,.apricot,.plum,.peach,.pear,.apple,.fig,.olive]{XCTAssertFalse(preset.settings.isIdentity)}} }
