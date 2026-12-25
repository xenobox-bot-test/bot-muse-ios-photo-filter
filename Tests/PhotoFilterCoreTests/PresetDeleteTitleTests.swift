import XCTest
@testable import PhotoFilterCore

@MainActor
final class PresetDeleteTitleTests: XCTestCase {
    func testDeleteButtonShowsPresetName() {
        let url = FileManager.default.temporaryDirectory.appendingPathComponent("preset-delete-title.json")
        let model = CustomPresetModel(store: PresetStore(fileURL: url))
        let preset = CustomPreset(name: "노을", settings: FilterSettings())
        XCTAssertEqual(model.deleteButtonTitle(for: preset), "삭제 노을")
    }
}
