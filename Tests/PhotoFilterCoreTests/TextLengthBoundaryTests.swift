import XCTest
@testable import PhotoFilterCore

final class TextLengthBoundaryTests: XCTestCase {
    func testPresetNameIsTrimmedAndBounded() {
        let preset = CustomPreset(name: "  " + String(repeating: "가", count: 100) + "  ", settings: .identity)
        XCTAssertEqual(preset.name.count, 80)
    }

    func testPhotoTitleAndAlbumAreTrimmedAndBounded() {
        let photo = PhotoItem(title: "  " + String(repeating: "제", count: 150), album: String(repeating: "앨", count: 100) + "  ")
        XCTAssertEqual(photo.title.count, 120)
        XCTAssertEqual(photo.album.count, 80)
    }

    func testShortTextIsPreserved() {
        let photo = PhotoItem(title: "바다", album: "여행")
        XCTAssertEqual(photo.title, "바다")
        XCTAssertEqual(photo.album, "여행")
    }
}
