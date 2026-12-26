import XCTest
@testable import PhotoFilterCore
final class LibrarySearchCaseTermsTests: XCTestCase {
    func testSearch() {
        let library = PhotoLibrary(photos: [PhotoItem(title: "Oak", album: "Trees", tags: ["nature"])])
        XCTAssertEqual(library.search("TREES,NATURE").count, 1)
    }
}
