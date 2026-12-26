import XCTest
@testable import PhotoFilterCore
final class LibrarySearchPlusTests: XCTestCase {
    func testPlusTerms() {
        let library = PhotoLibrary(photos: [PhotoItem(title: "Oak", album: "Trees", tags: ["nature"])])
        XCTAssertEqual(library.search("trees+nature").count, 1)
    }
}
