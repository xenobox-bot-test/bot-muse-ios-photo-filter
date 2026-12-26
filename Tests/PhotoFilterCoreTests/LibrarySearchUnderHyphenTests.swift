import XCTest
@testable import PhotoFilterCore
final class LibrarySearchUnderHyphenTests: XCTestCase {
    func testTerms() {
        let library = PhotoLibrary(photos: [PhotoItem(title: "Oak", album: "Trees", tags: ["nature"])])
        XCTAssertEqual(library.search("trees_-nature").count, 1)
    }
}
