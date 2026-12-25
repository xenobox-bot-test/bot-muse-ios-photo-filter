import XCTest
@testable import PhotoFilterCore
@MainActor final class PresetCountUITests: XCTestCase { func testText(){let m=CustomPresetModel(store:PresetStore(fileURL:FileManager.default.temporaryDirectory.appendingPathComponent("x.json")));XCTAssertFalse(m.presetCountText.isEmpty)} }
