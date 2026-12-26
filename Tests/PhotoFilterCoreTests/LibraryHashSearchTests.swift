import XCTest
@testable import PhotoFilterCore
final class LibraryHashSearchTests: XCTestCase {
    func testFilter() {
        let library = PhotoLibrary(photos: [PhotoItem(title: "Oak", album: "Trees", tags: ["nature"])])
        XCTAssertEqual(library.search("#nature").count, 1)
    }
}
