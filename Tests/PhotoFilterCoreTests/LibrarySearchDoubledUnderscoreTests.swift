import XCTest
@testable import PhotoFilterCore
final class LibrarySearchDoubledUnderscoreTests: XCTestCase {
    func testSearch() {
        let library = PhotoLibrary(photos: [PhotoItem(title: "Oak", album: "Trees", tags: ["nature"])])
        XCTAssertEqual(library.search("oak__trees").count, 1)
    }
}
