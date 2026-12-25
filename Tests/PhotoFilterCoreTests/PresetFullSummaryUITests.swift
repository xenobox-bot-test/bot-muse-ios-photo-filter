import XCTest
@testable import PhotoFilterCore
@MainActor final class PresetFullSummaryUITests: XCTestCase { func testText(){let m=CustomPresetModel(store:PresetStore(fileURL:FileManager.default.temporaryDirectory.appendingPathComponent("z.json")));XCTAssertTrue(m.presetFullSummaryText.contains("100"))} }
