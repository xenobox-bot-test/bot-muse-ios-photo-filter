import XCTest
@testable import PhotoFilterCore

final class PhotoItemMutationBoundaryTests: XCTestCase {
    func testTitleMutationIsTrimmedAndBounded() {
        var item = PhotoItem(title: "사진", album: "앨범")
        item.title = "  " + String(repeating: "가", count: 200) + "  "
        XCTAssertEqual(item.title.count, 120)
    }

    func testAlbumMutationIsTrimmedAndBounded() {
        var item = PhotoItem(title: "사진", album: "앨범")
        item.album = "  " + String(repeating: "나", count: 200) + "  "
        XCTAssertEqual(item.album.count, 80)
    }

    func testTagsMutationIsNormalized() {
        var item = PhotoItem(title: "사진", album: "앨범")
        item.tags = [" 여행 ", "여행", "", "가족"]
        XCTAssertEqual(item.tags, ["가족", "여행"])
    }
}
