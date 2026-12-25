import XCTest
@testable import PhotoFilterCore
@MainActor final class PresetLimitTextTests: XCTestCase { func testText(){let m=CustomPresetModel(store:PresetStore(fileURL:FileManager.default.temporaryDirectory.appendingPathComponent("g.json")));XCTAssertEqual(m.presetLimitText,"최대 프리셋 \(m.maxPresetCount)개")} }
