import XCTest
@testable import PhotoFilterCore
final class LibrarySearchMoveCaseSearchTests: XCTestCase {
    func testSearch() {
        let library = PhotoLibrary(photos: [PhotoItem(title: "Oak", album: "Trees", tags: ["nature"])])
        XCTAssertEqual(library.search("OAK").count, 1)
    }
}
