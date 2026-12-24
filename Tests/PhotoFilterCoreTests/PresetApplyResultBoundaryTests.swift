import XCTest
@testable import PhotoFilterCore

final class PresetApplyResultBoundaryTests: XCTestCase {
    func testOriginalDisplayName() {
        XCTAssertEqual(FilterPreset.original.displayName, "원본")
    }

    func testMonoDisplayName() {
        XCTAssertEqual(FilterPreset.mono.displayName, "흑백")
    }

    func testPresetDisplayNamesUnique() {
        XCTAssertEqual(Set(FilterPreset.allCases.map(\.displayName)).count, FilterPreset.allCases.count)
    }
}
