import XCTest
@testable import PhotoFilterCore
final class LibrarySearchCarriageTermsTests: XCTestCase {
    func testSearch() {
        let library = PhotoLibrary(photos: [PhotoItem(title: "Oak", album: "Trees", tags: ["nature"])])
        XCTAssertEqual(library.search("trees\rnature").count, 1)
    }
}
