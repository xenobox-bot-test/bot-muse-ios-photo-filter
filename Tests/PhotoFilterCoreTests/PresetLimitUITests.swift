import XCTest
@testable import PhotoFilterCore
@MainActor final class PresetLimitUITests: XCTestCase { func testText(){let m=CustomPresetModel(store:PresetStore(fileURL:FileManager.default.temporaryDirectory.appendingPathComponent("u1.json")));XCTAssertFalse(m.presetLimitText.isEmpty)} }
