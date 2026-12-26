import XCTest
@testable import PhotoFilterCore
final class LibrarySearchWhitespaceTermsTests: XCTestCase {
    func testSearch() {
        let library = PhotoLibrary(photos: [PhotoItem(title: "Oak", album: "Trees", tags: ["nature"])])
        XCTAssertEqual(library.search("   ").count, 1)
    }
}
