import XCTest
@testable import PhotoFilterCore
final class LibrarySpaceTagTests: XCTestCase {
    func testFilter() {
        let library = PhotoLibrary(photos: [PhotoItem(title: "Oak", album: "Trees", tags: ["nature"])])
        XCTAssertEqual(library.photos(album: nil, tag: "   ").count, 1)
    }
}
