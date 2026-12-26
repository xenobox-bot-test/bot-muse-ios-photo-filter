import XCTest
@testable import PhotoFilterCore
final class LibrarySearchReverseTermsTests: XCTestCase {
    func testSearch() {
        let library = PhotoLibrary(photos: [PhotoItem(title: "Oak", album: "Trees", tags: ["nature"])])
        XCTAssertEqual(library.search("nature,trees").count, 1)
    }
}
