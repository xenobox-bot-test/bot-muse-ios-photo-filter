import XCTest
@testable import PhotoFilterCore
@MainActor final class PresetRenameCaseTests: XCTestCase {
    func testRenameClearsError() throws {
        let url = FileManager.default.temporaryDirectory.appendingPathComponent("prc-\(UUID().uuidString).json")
        let model = CustomPresetModel(store: PresetStore(fileURL: url))
        XCTAssertTrue(model.save(name: "Oak", settings: FilterSettings()))
        let preset = try XCTUnwrap(model.presets.first)
        XCTAssertFalse(model.rename(preset, to: " "))
        XCTAssertTrue(model.hasError)
        XCTAssertTrue(model.rename(preset, to: "Pine"))
        XCTAssertFalse(model.hasError)
    }
}
