import XCTest
@testable import PhotoFilterCore
@MainActor final class PresetSummaryTextTests: XCTestCase { func testText(){let m=CustomPresetModel(store:PresetStore(fileURL:FileManager.default.temporaryDirectory.appendingPathComponent("k.json")));XCTAssertTrue(m.presetSummaryText.contains("프리셋"))} }
