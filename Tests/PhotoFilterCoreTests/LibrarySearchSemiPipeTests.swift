import XCTest
@testable import PhotoFilterCore
final class LibrarySearchSemiPipeTests: XCTestCase {
    func testTerms() {
        let library = PhotoLibrary(photos: [PhotoItem(title: "Oak", album: "Trees", tags: ["nature"])])
        XCTAssertEqual(library.search("trees;|nature").count, 1)
    }
}
