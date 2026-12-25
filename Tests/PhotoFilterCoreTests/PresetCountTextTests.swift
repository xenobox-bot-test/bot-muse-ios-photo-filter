import XCTest
@testable import PhotoFilterCore
@MainActor final class PresetCountTextTests: XCTestCase {
 func testPresetCountText() { let m=CustomPresetModel(store: PresetStore(fileURL: FileManager.default.temporaryDirectory.appendingPathComponent("b.json"))); XCTAssertEqual(m.presetCountText,"프리셋 \(m.presetCount)개") }
}
