import XCTest
@testable import PhotoFilterCore
final class LibrarySearchThreeTermTests: XCTestCase {
    func testSearch() {
        let library = PhotoLibrary(photos: [PhotoItem(title: "Oak", album: "Trees", tags: ["nature"])])
        XCTAssertEqual(library.search("oak trees nature").count, 1)
    }
}
