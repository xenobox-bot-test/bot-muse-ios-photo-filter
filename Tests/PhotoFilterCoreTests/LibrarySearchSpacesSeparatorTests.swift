import XCTest
@testable import PhotoFilterCore
final class LibrarySearchSpacesSeparatorTests: XCTestCase {
    func testSearch() {
        let library = PhotoLibrary(photos: [PhotoItem(title: "Oak", album: "Trees", tags: ["nature"])])
        XCTAssertEqual(library.search(" trees , nature ").count, 1)
    }
}
