import XCTest
@testable import PhotoFilterCore

final class PresetLibraryTests: XCTestCase {
    func testPresetStoreRoundTrip() throws {
        let directory = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        let store = PresetStore(fileURL: directory.appendingPathComponent("presets.json"))
        XCTAssertEqual(try store.load(), [])
        let preset = CustomPreset(name: "  여름  ", settings: FilterSettings(exposure: 9, contrast: 1.2, saturation: 1.4))
        try store.save([preset])
        let loaded = try store.load()
        XCTAssertEqual(loaded.first?.name, "여름")
        XCTAssertEqual(loaded.first?.settings.exposure, 2)
    }

    func testLibraryFiltersByAlbumAndTag() {
        let library = PhotoLibrary(photos: [
            PhotoItem(title: "바다", album: "여행", tags: ["Blue", "summer"]),
            PhotoItem(title: "산", album: "여행", tags: ["green"]),
            PhotoItem(title: "집", album: "일상", tags: ["blue"])
        ])
        XCTAssertEqual(library.albums, ["여행", "일상"])
        XCTAssertEqual(library.photos(album: "여행", tag: "BLUE").map(\.title), ["바다"])
    }
}
