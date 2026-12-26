import XCTest
@testable import PhotoFilterCore
final class LibrarySearchPercentQuestionTests: XCTestCase {
    func testTerms() {
        let library = PhotoLibrary(photos: [PhotoItem(title: "Oak", album: "Trees", tags: ["nature"])])
        XCTAssertEqual(library.search("trees%?nature").count, 1)
    }
}
