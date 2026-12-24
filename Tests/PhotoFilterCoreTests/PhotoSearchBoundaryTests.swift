import XCTest
@testable import PhotoFilterCore

final class PhotoSearchBoundaryTests: XCTestCase {
    private var library: PhotoLibrary {
        PhotoLibrary(photos: [PhotoItem(title: "Sea Day", album: "여행", tags: ["바다"]), PhotoItem(title: "집", album: "일상", tags: ["고양이"])])
    }

    func testEmptySearchReturnsAll() {
        XCTAssertEqual(library.search(" \n").count, 2)
    }

    func testSearchTrimsAndIgnoresCase() {
        XCTAssertEqual(library.search(" sea ").map(\.title), ["Sea Day"])
        XCTAssertEqual(library.search("고양").map(\.title), ["집"])
    }

    func testLongSearchIsBounded() {
        XCTAssertTrue(library.search(String(repeating: "가", count: 121)).isEmpty)
    }
}
