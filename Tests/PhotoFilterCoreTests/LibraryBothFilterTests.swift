import XCTest
@testable import PhotoFilterCore
final class LibraryBothFilterTests: XCTestCase {
    func testFilter() {
        let library = PhotoLibrary(photos: [PhotoItem(title: "Oak", album: "Trees", tags: ["nature"])])
        XCTAssertEqual(library.photos(album: "Trees", tag: "nature").count, 1)
    }
}
