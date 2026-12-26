import XCTest
@testable import PhotoFilterCore
final class LibrarySearchMoveNewlineSearchTests: XCTestCase {
    func testSearch() {
        let library = PhotoLibrary(photos: [PhotoItem(title: "Oak", album: "Trees", tags: ["nature"])])
        XCTAssertEqual(library.search("oak\ntrees").count, 1)
    }
}
