import XCTest
@testable import PhotoFilterCore
final class LibraryTrimAlbumFilterTests: XCTestCase {
    func testFilter() {
        let library = PhotoLibrary(photos: [PhotoItem(title: "Oak", album: "Trees", tags: ["nature"])])
        XCTAssertEqual(library.photos(album: " Trees ", tag: nil).count, 1)
    }
}
