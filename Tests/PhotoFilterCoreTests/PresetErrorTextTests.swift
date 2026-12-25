import XCTest
@testable import PhotoFilterCore
@MainActor final class PresetErrorTextTests: XCTestCase { func testText(){let m=CustomPresetModel(store:PresetStore(fileURL:FileManager.default.temporaryDirectory.appendingPathComponent("i.json")));XCTAssertFalse(m.presetErrorText.isEmpty)} }
