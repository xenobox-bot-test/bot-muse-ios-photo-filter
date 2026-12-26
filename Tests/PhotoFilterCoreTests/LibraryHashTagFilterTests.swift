import XCTest
@testable import PhotoFilterCore
final class LibraryHashTagFilterTests: XCTestCase {
    func testFilter() {
        let library = PhotoLibrary(photos: [PhotoItem(title: "Oak", album: "Trees", tags: ["nature"])])
        XCTAssertEqual(library.photos(album: nil, tag: "#nature").count, 1)
    }
}
