import XCTest
@testable import PhotoFilterCore
final class LibrarySearchSeasonTests: XCTestCase {
    func testSearch() {
        let library = PhotoLibrary(photos: [PhotoItem(title: "Oak", album: "Trees", tags: ["nature"])])
        XCTAssertEqual(library.search("oak nature").count, 1)
    }
}
