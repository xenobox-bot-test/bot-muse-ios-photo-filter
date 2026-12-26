import XCTest
@testable import PhotoFilterCore
final class LibrarySearchBracketTests: XCTestCase {
    func testSearch() {
        let library = PhotoLibrary(photos: [PhotoItem(title: "Oak", album: "Trees", tags: ["nature"])])
        XCTAssertEqual(library.search("[oak][trees]").count, 1)
    }
}
