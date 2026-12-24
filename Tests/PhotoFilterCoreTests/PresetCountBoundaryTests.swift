import Foundation
import XCTest
@testable import PhotoFilterCore

@MainActor
final class PresetCountBoundaryTests: XCTestCase {
    private func makeModel(maxPresetCount: Int) -> CustomPresetModel {
        let url = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString).appendingPathExtension("json")
        return CustomPresetModel(store: PresetStore(fileURL: url), maxPresetCount: maxPresetCount)
    }

    func testNewPresetBeyondLimitIsRejected() {
        let model = makeModel(maxPresetCount: 2)
        XCTAssertTrue(model.save(name: "하나", settings: .identity))
        XCTAssertTrue(model.save(name: "둘", settings: .identity))
        XCTAssertFalse(model.save(name: "셋", settings: .identity))
        XCTAssertEqual(model.presets.count, 2)
        XCTAssertEqual(model.errorMessage, "프리셋은 최대 2개까지 저장할 수 있어요")
    }

    func testReplacingPresetAtLimitIsAllowed() {
        let model = makeModel(maxPresetCount: 1)
        XCTAssertTrue(model.save(name: "하나", settings: .identity))
        XCTAssertTrue(model.save(name: "하나", settings: FilterSettings(exposure: 0.5)))
        XCTAssertEqual(model.presets.count, 1)
        XCTAssertEqual(model.presets[0].settings.exposure, 0.5, accuracy: 0.0001)
    }

    func testNonPositivePresetLimitFallsBackToOne() {
        let model = makeModel(maxPresetCount: 0)
        XCTAssertEqual(model.maxPresetCount, 1)
    }
}
