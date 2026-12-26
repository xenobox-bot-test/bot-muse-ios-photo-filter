import XCTest
@testable import PhotoFilterCore
final class LibrarySearchMoveSpaceSearchTests: XCTestCase {
    func testSearch() {
        let library = PhotoLibrary(photos: [PhotoItem(title: "Oak", album: "Trees", tags: ["nature"])])
        XCTAssertEqual(library.search(" oak ").count, 1)
    }
}
