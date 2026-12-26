import XCTest
@testable import PhotoFilterCore
final class LibrarySearchDuplicateTermsTests: XCTestCase {
    func testSearch() {
        let library = PhotoLibrary(photos: [PhotoItem(title: "Oak", album: "Trees", tags: ["nature"])])
        XCTAssertEqual(library.search("trees,trees").count, 1)
    }
}
