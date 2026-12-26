import XCTest
@testable import PhotoFilterCore
final class LibrarySearchNoMatchTermsTests: XCTestCase {
    func testSearch() {
        let library = PhotoLibrary(photos: [PhotoItem(title: "Oak", album: "Trees", tags: ["nature"])])
        XCTAssertEqual(library.search("oak,missing").count, 0)
    }
}
