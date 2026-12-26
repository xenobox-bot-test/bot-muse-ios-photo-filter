import XCTest
@testable import PhotoFilterCore
final class LibrarySearchUnicodeTests: XCTestCase {
    func testSearch() {
        let library = PhotoLibrary(photos: [PhotoItem(title: "Oak", album: "Trees", tags: ["nature"])])
        XCTAssertEqual(library.search("oak trees nature").count, 1)
    }
}
