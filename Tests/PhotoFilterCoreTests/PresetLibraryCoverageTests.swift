import XCTest
@testable import PhotoFilterCore

final class PresetLibraryCoverageTests: XCTestCase {
    func testDecodedSettingsAreClamped() throws {
        let json = Data(#"{"exposure":99,"contrast":0,"saturation":99}"#.utf8)
        let settings = try JSONDecoder().decode(FilterSettings.self, from: json)
        XCTAssertEqual(settings, FilterSettings(exposure: 2, contrast: 0.5, saturation: 2))
    }

    func testPhotoTagsNormalizeAndDeduplicate() {
        let photo = PhotoItem(title: "x", album: "a", tags: ["Blue", "blue", "Art"])
        XCTAssertEqual(photo.tags, ["art", "blue"])
        let library = PhotoLibrary(photos: [photo])
        XCTAssertEqual(library.tags, ["art", "blue"])
        XCTAssertEqual(library.photos(album: nil, tag: nil).count, 1)
    }
}
