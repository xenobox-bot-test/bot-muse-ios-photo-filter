import XCTest
@testable import PhotoFilterCore
final class LibrarySearchColorTests: XCTestCase {
    func testSearch() {
        let library = PhotoLibrary(photos: [PhotoItem(title: "Oak", album: "Trees", tags: ["nature"])])
        XCTAssertEqual(library.search("oak trees nature").count, 1)
    }
}
