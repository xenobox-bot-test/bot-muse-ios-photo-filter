import XCTest
@testable import PhotoFilterCore
final class LibrarySearchTagCaseTests: XCTestCase {
    func testSearch() {
        let library = PhotoLibrary(photos: [PhotoItem(title: "Oak", album: "Trees", tags: ["nature"])])
        XCTAssertEqual(library.search("NATURE").count, 1)
    }
}
