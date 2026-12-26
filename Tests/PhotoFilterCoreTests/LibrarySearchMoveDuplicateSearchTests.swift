import XCTest
@testable import PhotoFilterCore
final class LibrarySearchMoveDuplicateSearchTests: XCTestCase {
    func testSearch() {
        let library = PhotoLibrary(photos: [PhotoItem(title: "Oak", album: "Trees", tags: ["nature"])])
        XCTAssertEqual(library.search("oak,oak").count, 1)
    }
}
