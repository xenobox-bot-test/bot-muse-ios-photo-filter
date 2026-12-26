import XCTest
@testable import PhotoFilterCore
final class LibrarySearchLongTests: XCTestCase {
    func testSearch() {
        let library = PhotoLibrary(photos: [PhotoItem(title: "Oak", album: "Trees", tags: ["nature"])])
        XCTAssertEqual(library.search("oak trees nature extra").count, 0)
    }
}
