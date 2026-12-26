import XCTest
@testable import PhotoFilterCore
final class LibrarySearchMoveSearchTests: XCTestCase {
    func testSearch() {
        let library = PhotoLibrary(photos: [PhotoItem(title: "Oak", album: "Trees", tags: ["nature"])])
        XCTAssertEqual(library.search("trees").count, 1)
    }
}
