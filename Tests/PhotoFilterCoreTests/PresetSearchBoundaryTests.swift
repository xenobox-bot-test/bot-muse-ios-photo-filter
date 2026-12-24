import Foundation
import XCTest
@testable import PhotoFilterCore

@MainActor
final class PresetSearchBoundaryTests: XCTestCase {
    private func model() -> CustomPresetModel {
        let url = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        let model = CustomPresetModel(store: PresetStore(fileURL: url))
        model.save(name: "Warm Day", settings: .identity)
        model.save(name: "차가운 밤", settings: .identity)
        return model
    }

    func testEmptySearchReturnsAll() {
        XCTAssertEqual(model().search(" \n").count, 2)
    }

    func testSearchTrimsAndIgnoresCase() {
        XCTAssertEqual(model().search(" warm ").map(\.name), ["Warm Day"])
    }

    func testLongSearchIsBounded() {
        XCTAssertTrue(model().search(String(repeating: "가", count: 81)).isEmpty)
    }
}
