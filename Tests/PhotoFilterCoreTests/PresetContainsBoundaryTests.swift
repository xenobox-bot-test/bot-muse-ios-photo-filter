import Foundation
import XCTest
@testable import PhotoFilterCore

@MainActor
final class PresetContainsBoundaryTests: XCTestCase {
    private func model() -> CustomPresetModel {
        CustomPresetModel(store: PresetStore(fileURL: FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)))
    }

    func testContainsSavedPreset() {
        let model = model()
        model.save(name: "Warm", settings: .identity)
        XCTAssertTrue(model.contains(name: " warm "))
    }

    func testContainsMissingPreset() {
        XCTAssertFalse(model().contains(name: "Warm"))
    }

    func testContainsEmptyName() {
        XCTAssertFalse(model().contains(name: " "))
    }
}
