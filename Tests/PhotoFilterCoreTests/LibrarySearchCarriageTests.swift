import XCTest
@testable import PhotoFilterCore
final class LibrarySearchCarriageTests: XCTestCase {
    func testSearch() {
        let library = PhotoLibrary(photos: [PhotoItem(title: "Oak", album: "Trees", tags: ["nature"])])
        XCTAssertEqual(library.search("oak\rtrees\rnature").count, 1)
    }
}
