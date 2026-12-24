import XCTest
@testable import PhotoFilterCore

final class LibraryFilterBoundaryTests: XCTestCase {
    private var library: PhotoLibrary {
        PhotoLibrary(photos: [PhotoItem(title: "하나", album: "여행", tags: ["바다"]), PhotoItem(title: "둘", album: "집", tags: ["고양이"])])
    }

    func testEmptyFiltersMatchAll() {
        XCTAssertEqual(library.photos(album: " ", tag: "\n").count, 2)
    }

    func testFiltersAreTrimmedAndTagLowercased() {
        XCTAssertEqual(library.photos(album: " 여행 ", tag: " 바다 ").map(\.title), ["하나"])
    }

    func testLongFiltersAreBounded() {
        XCTAssertTrue(library.photos(album: String(repeating: "앨", count: 81), tag: nil).isEmpty)
    }
}
