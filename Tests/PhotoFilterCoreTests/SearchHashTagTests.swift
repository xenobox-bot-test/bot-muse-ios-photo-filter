import XCTest
@testable import PhotoFilterCore
final class SearchHashTagTests: XCTestCase {
    func testSearchHash() {
        let library = PhotoLibrary(photos: [PhotoItem(title: "Oak", album: "Trees", tags: ["nature"])])
        XCTAssertEqual(library.search("#nature").count, 1)
        XCTAssertEqual(library.photos(album: nil, tag: "#Nature").count, 1)
    }
}
