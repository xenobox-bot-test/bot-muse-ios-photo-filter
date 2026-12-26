import XCTest
@testable import PhotoFilterCore
final class LibrarySearchHashTermsTests: XCTestCase {
    func testHashTerms() {
        let library = PhotoLibrary(photos: [PhotoItem(title: "Oak", album: "Trees", tags: ["nature"])])
        XCTAssertEqual(library.search("#trees #nature").count, 1)
    }
}
