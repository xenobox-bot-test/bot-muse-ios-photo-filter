import XCTest
@testable import PhotoFilterCore

@MainActor
final class CustomPresetCoverageTests: XCTestCase {
    func testCorruptedPresetFileShowsError() throws {
        let url = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString).appendingPathComponent("presets.json")
        try FileManager.default.createDirectory(at: url.deletingLastPathComponent(), withIntermediateDirectories: true)
        try Data("not-json".utf8).write(to: url)
        let model = CustomPresetModel(store: PresetStore(fileURL: url))
        XCTAssertTrue(model.presets.isEmpty)
        XCTAssertNotNil(model.errorMessage)
    }

    func testNameWhitespaceIsTrimmedBeforeSaving() {
        let url = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString).appendingPathComponent("presets.json")
        let model = CustomPresetModel(store: PresetStore(fileURL: url))
        XCTAssertTrue(model.save(name: "  바다  ", settings: .identity))
        XCTAssertEqual(model.presets.first?.name, "바다")
    }

    func testDeletingUnknownPresetKeepsExistingPresets() {
        let url = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString).appendingPathComponent("presets.json")
        let model = CustomPresetModel(store: PresetStore(fileURL: url))
        model.save(name: "도시", settings: FilterPreset.vivid.settings)
        model.delete(CustomPreset(name: "없는 프리셋", settings: .identity))
        XCTAssertEqual(model.presets.map(\.name), ["도시"])
    }
}
