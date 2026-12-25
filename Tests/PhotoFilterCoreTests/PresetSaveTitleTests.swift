import XCTest
@testable import PhotoFilterCore

@MainActor
final class PresetSaveTitleTests: XCTestCase {
    func testSaveButtonShowsPresetName() {
        let url = FileManager.default.temporaryDirectory.appendingPathComponent("preset-save-title.json")
        let model = CustomPresetModel(store: PresetStore(fileURL: url))
        XCTAssertEqual(model.saveButtonTitle(name: "  "), "저장")
        XCTAssertEqual(model.saveButtonTitle(name: " 노을 "), "저장 노을")
    }
}
