import XCTest
@testable import PhotoFilterCore
final class LibrarySearchMoveUnderscoreSearchTests: XCTestCase {
    func testSearch() {
        let library = PhotoLibrary(photos: [PhotoItem(title: "Oak", album: "Trees", tags: ["nature"])])
        XCTAssertEqual(library.search("oak_trees").count, 1)
    }
}
