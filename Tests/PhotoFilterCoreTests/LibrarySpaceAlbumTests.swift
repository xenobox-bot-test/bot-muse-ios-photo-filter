import XCTest
@testable import PhotoFilterCore
final class LibrarySpaceAlbumTests: XCTestCase {
    func testFilter() {
        let library = PhotoLibrary(photos: [PhotoItem(title: "Oak", album: "Trees", tags: ["nature"])])
        XCTAssertEqual(library.photos(album: "   ", tag: nil).count, 1)
    }
}
