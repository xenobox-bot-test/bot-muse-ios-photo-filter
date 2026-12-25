import XCTest
@testable import PhotoFilterCore
@MainActor final class RemainingPresetTextTests: XCTestCase { func testText(){let m=CustomPresetModel(store:PresetStore(fileURL:FileManager.default.temporaryDirectory.appendingPathComponent("e.json")));XCTAssertEqual(m.remainingPresetText,"남은 프리셋 \(m.remainingPresetCount)개")} }
