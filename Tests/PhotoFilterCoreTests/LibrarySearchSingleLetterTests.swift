import XCTest
@testable import PhotoFilterCore
final class LibrarySearchSingleLetterTests: XCTestCase {
    func testSearch() {
        let library = PhotoLibrary(photos: [PhotoItem(title: "Oak", album: "Trees", tags: ["nature"])])
        XCTAssertEqual(library.search("o t n").count, 1)
    }
}
