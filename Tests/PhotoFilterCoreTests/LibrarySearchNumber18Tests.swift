import XCTest
@testable import PhotoFilterCore
final class LibrarySearchNumber18Tests: XCTestCase { func testSearch() { let library = PhotoLibrary(photos: [PhotoItem(title: "Oak", album: "Nature", tags: ["trees"])]); XCTAssertEqual(library.search("nature oak").count, 1) } }
