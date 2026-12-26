import XCTest
@testable import PhotoFilterCore
final class LibrarySearchCommasTests: XCTestCase {
    func testCommaTerms() {
        let library = PhotoLibrary(photos: [PhotoItem(title: "Oak", album: "Trees", tags: ["nature"])])
        XCTAssertEqual(library.search("trees,nature").count, 1)
    }
}
