import XCTest
@testable import PhotoFilterCore
final class LibrarySearchMoveNoMatchTests: XCTestCase {
    func testSearch() {
        let library = PhotoLibrary(photos: [PhotoItem(title: "Oak", album: "Trees", tags: ["nature"])])
        XCTAssertEqual(library.search("missing").count, 0)
    }
}
