import XCTest
@testable import PhotoFilterCore
final class LibrarySearchNewlineTermsTests: XCTestCase {
    func testSearch() {
        let library = PhotoLibrary(photos: [PhotoItem(title: "Oak", album: "Trees", tags: ["nature"])])
        XCTAssertEqual(library.search("trees\nnature").count, 1)
    }
}
