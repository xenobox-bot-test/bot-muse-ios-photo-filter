import Foundation
import XCTest
@testable import PhotoFilterCore

@MainActor
final class PresetSaveBoundaryTests: XCTestCase {
    private func model() -> CustomPresetModel {
        CustomPresetModel(store: PresetStore(fileURL: FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)))
    }

    func testWhitespaceNameIsRejected() {
        let model = model()
        XCTAssertFalse(model.save(name: " \n", settings: .identity))
        XCTAssertEqual(model.errorMessage, "프리셋 이름을 입력해 주세요")
    }

    func testLongNameIsBoundedAndReplaced() {
        let model = model()
        let name = String(repeating: "프", count: 501)
        XCTAssertTrue(model.save(name: name, settings: .identity))
        XCTAssertTrue(model.save(name: name, settings: FilterSettings(exposure: 1, contrast: 1, saturation: 1)))
        XCTAssertEqual(model.presets.count, 1)
        XCTAssertEqual(model.presets.first?.name.count, 80)
    }

    func testNameIsTrimmed() {
        let model = model()
        XCTAssertTrue(model.save(name: " 따뜻함 ", settings: .identity))
        XCTAssertEqual(model.presets.first?.name, "따뜻함")
    }
}
