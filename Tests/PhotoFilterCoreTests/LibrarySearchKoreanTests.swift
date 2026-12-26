import XCTest
@testable import PhotoFilterCore
final class LibrarySearchKoreanTests: XCTestCase {
    func testSearch() {
        let library = PhotoLibrary(photos: [PhotoItem(title: "Oak", album: "Trees", tags: ["nature"])])
        XCTAssertEqual(library.search("trees nature oak").count, 1)
    }
}
