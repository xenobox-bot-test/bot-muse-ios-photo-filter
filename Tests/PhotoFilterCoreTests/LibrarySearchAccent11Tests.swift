import XCTest
@testable import PhotoFilterCore
final class LibrarySearchAccent11Tests: XCTestCase { func testSearch() { let library = PhotoLibrary(photos: [PhotoItem(title: "Oak", album: "Nature", tags: ["trees"])]); XCTAssertEqual(library.search("trees").count, 1) } }
