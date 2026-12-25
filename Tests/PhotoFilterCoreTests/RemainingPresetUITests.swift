import XCTest
@testable import PhotoFilterCore
@MainActor final class RemainingPresetUITests: XCTestCase { func testText(){let m=CustomPresetModel(store:PresetStore(fileURL:FileManager.default.temporaryDirectory.appendingPathComponent("v.json")));XCTAssertFalse(m.remainingPresetText.isEmpty)} }
