import XCTest
@testable import PhotoFilterCore
final class LibraryAlbumCaseFilterTests: XCTestCase {
    func testFilter() {
        let library = PhotoLibrary(photos: [PhotoItem(title: "Oak", album: "Trees", tags: ["nature"])])
        XCTAssertEqual(library.photos(album: "trees", tag: nil).count, 1)
    }
}
