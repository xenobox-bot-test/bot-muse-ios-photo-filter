import XCTest
@testable import PhotoFilterCore
final class LibrarySearchReverseTests: XCTestCase {
    func testSearch() {
        let library = PhotoLibrary(photos: [PhotoItem(title: "Oak", album: "Trees", tags: ["nature"])])
        XCTAssertEqual(library.search("nature trees oak").count, 1)
    }
}
