import Foundation
import XCTest
@testable import PhotoFilterCore

@MainActor
final class PresetSaveResultBoundaryTests: XCTestCase {
    private func model() -> CustomPresetModel {
        CustomPresetModel(store: PresetStore(fileURL: FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)))
    }

    func testCaseVariantReplacesPreset() {
        let model = model()
        model.save(name: "Warm", settings: .identity)
        model.save(name: "warm", settings: FilterSettings(exposure: 1, contrast: 1, saturation: 1))
        XCTAssertEqual(model.presets.count, 1)
        XCTAssertEqual(model.presets.first?.settings.exposure, 1)
    }

    func testDifferentNameAddsPreset() {
        let model = model()
        model.save(name: "Warm", settings: .identity)
        model.save(name: "Cool", settings: .identity)
        XCTAssertEqual(model.presets.count, 2)
    }

    func testReplacementKeepsLatestName() {
        let model = model()
        model.save(name: "Warm", settings: .identity)
        model.save(name: "WARM", settings: .identity)
        XCTAssertEqual(model.presets.first?.name, "WARM")
    }
}
