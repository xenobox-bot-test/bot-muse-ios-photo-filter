import XCTest
@testable import PhotoFilterCore
final class LibrarySearchPartialTests: XCTestCase {
    func testSearch() {
        let library = PhotoLibrary(photos: [PhotoItem(title: "Oak", album: "Trees", tags: ["nature"])])
        XCTAssertEqual(library.search("oa tr na").count, 1)
    }
}
