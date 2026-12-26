import XCTest
@testable import PhotoFilterCore
final class LibrarySearchTabTermsTests: XCTestCase {
    func testSearch() {
        let library = PhotoLibrary(photos: [PhotoItem(title: "Oak", album: "Trees", tags: ["nature"])])
        XCTAssertEqual(library.search("trees\tnature").count, 1)
    }
}
