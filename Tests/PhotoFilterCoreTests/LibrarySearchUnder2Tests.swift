import XCTest
@testable import PhotoFilterCore
final class LibrarySearchUnder2Tests: XCTestCase {
    func testTerms() {
        let library = PhotoLibrary(photos: [PhotoItem(title: "Oak", album: "Trees", tags: ["nature"])])
        XCTAssertEqual(library.search("trees__nature").count, 1)
    }
}
