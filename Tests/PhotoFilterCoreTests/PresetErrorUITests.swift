import XCTest
@testable import PhotoFilterCore
@MainActor final class PresetErrorUITests: XCTestCase { func testText(){let m=CustomPresetModel(store:PresetStore(fileURL:FileManager.default.temporaryDirectory.appendingPathComponent("t.json")));XCTAssertFalse(m.presetErrorText.isEmpty)} }
