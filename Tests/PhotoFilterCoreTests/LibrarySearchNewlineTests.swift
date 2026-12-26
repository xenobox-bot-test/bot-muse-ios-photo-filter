import XCTest
@testable import PhotoFilterCore
final class LibrarySearchNewlineTests: XCTestCase {
    func testSearch() {
        let library = PhotoLibrary(photos: [PhotoItem(title: "Oak", album: "Trees", tags: ["nature"])])
        XCTAssertEqual(library.search("oak\ntrees\nnature").count, 1)
    }
}
