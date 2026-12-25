import XCTest
@testable import PhotoFilterCore
@MainActor final class PresetSummaryUITests: XCTestCase { func testText(){let m=CustomPresetModel(store:PresetStore(fileURL:FileManager.default.temporaryDirectory.appendingPathComponent("r.json")));XCTAssertFalse(m.presetSummaryText.isEmpty)} }
