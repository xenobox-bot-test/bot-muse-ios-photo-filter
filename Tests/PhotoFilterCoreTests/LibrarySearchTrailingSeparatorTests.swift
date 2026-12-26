import XCTest
@testable import PhotoFilterCore
final class LibrarySearchTrailingSeparatorTests: XCTestCase {
    func testSearch() {
        let library = PhotoLibrary(photos: [PhotoItem(title: "Oak", album: "Trees", tags: ["nature"])])
        XCTAssertEqual(library.search("trees,").count, 1)
    }
}
