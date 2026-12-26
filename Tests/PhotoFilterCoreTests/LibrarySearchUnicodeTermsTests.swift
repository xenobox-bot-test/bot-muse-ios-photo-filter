import XCTest
@testable import PhotoFilterCore
final class LibrarySearchUnicodeTermsTests: XCTestCase {
    func testSearch() {
        let library = PhotoLibrary(photos: [PhotoItem(title: "Oak", album: "Trees", tags: ["nature"])])
        XCTAssertEqual(library.search("🌲,nature").count, 0)
    }
}
