import XCTest
@testable import PhotoFilterCore
final class LibraryAlbumMissTests: XCTestCase {
    func testFilter() {
        let library = PhotoLibrary(photos: [PhotoItem(title: "Oak", album: "Trees", tags: ["nature"])])
        XCTAssertEqual(library.photos(album: "Pines", tag: nil).count, 0)
    }
}
