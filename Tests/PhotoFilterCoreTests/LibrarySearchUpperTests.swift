import XCTest
@testable import PhotoFilterCore
final class LibrarySearchUpperTests: XCTestCase {
    func testSearch() {
        let library = PhotoLibrary(photos: [PhotoItem(title: "Oak", album: "Trees", tags: ["nature"])])
        XCTAssertEqual(library.search("OAK TREES").count, 1)
    }
}
