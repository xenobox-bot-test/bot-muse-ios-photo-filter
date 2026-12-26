import XCTest
@testable import PhotoFilterCore
final class LibrarySearchLongTermsTests: XCTestCase {
    func testSearch() {
        let library = PhotoLibrary(photos: [PhotoItem(title: "Oak", album: "Trees", tags: ["nature"])])
        XCTAssertEqual(library.search("oakwood,treeside,naturely").count, 0)
    }
}
