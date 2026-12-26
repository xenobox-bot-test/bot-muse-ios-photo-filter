import XCTest
@testable import PhotoFilterCore
final class LibrarySearchMoveReverseSearchTests: XCTestCase {
    func testSearch() {
        let library = PhotoLibrary(photos: [PhotoItem(title: "Oak", album: "Trees", tags: ["nature"])])
        XCTAssertEqual(library.search("nature,oak").count, 1)
    }
}
