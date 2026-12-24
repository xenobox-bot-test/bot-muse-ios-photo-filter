import Foundation
import XCTest
@testable import PhotoFilterCore

final class StoreLoadBoundaryTests: XCTestCase {
    private func temporaryURL() -> URL {
        FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString).appendingPathExtension("json")
    }

    func testPresetLoadRemovesDuplicatesAndEmptyNames() throws {
        let url = temporaryURL()
        let id = UUID()
        let presets = [CustomPreset(id: id, name: "따뜻하게", settings: .identity), CustomPreset(id: id, name: "차갑게", settings: .identity), CustomPreset(name: "따뜻하게", settings: .identity), CustomPreset(name: " ", settings: .identity)]
        try JSONEncoder().encode(presets).write(to: url)
        XCTAssertEqual(try PresetStore(fileURL: url).load().map(\.name), ["따뜻하게"])
    }

    func testPhotoLoadRemovesDuplicateIDs() throws {
        let url = temporaryURL()
        let id = UUID()
        let photos = [PhotoItem(id: id, title: "첫째", album: "앨범"), PhotoItem(id: id, title: "둘째", album: "앨범")]
        try JSONEncoder().encode(photos).write(to: url)
        XCTAssertEqual(try PhotoLibraryStore(fileURL: url).load().map(\.title), ["첫째"])
    }

    func testPresetSaveBoundsCount() throws {
        let url = temporaryURL()
        let presets = (0..<105).map { CustomPreset(name: "프리셋 \($0)", settings: .identity) }
        try PresetStore(fileURL: url).save(presets)
        XCTAssertEqual(try PresetStore(fileURL: url).load().count, 100)
    }
}
