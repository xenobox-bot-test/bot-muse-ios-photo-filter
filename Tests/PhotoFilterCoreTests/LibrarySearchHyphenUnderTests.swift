import XCTest
@testable import PhotoFilterCore
final class LibrarySearchHyphenUnderTests: XCTestCase {
    func testTerms() {
        let library = PhotoLibrary(photos: [PhotoItem(title: "Oak", album: "Trees", tags: ["nature"])])
        XCTAssertEqual(library.search("trees-_nature").count, 1)
    }
}
