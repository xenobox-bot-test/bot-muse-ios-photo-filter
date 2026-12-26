import XCTest
@testable import PhotoFilterCore
final class LibrarySearchMoveTabSearchTests: XCTestCase {
    func testSearch() {
        let library = PhotoLibrary(photos: [PhotoItem(title: "Oak", album: "Trees", tags: ["nature"])])
        XCTAssertEqual(library.search("oak\ttrees").count, 1)
    }
}
