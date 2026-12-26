import XCTest
@testable import PhotoFilterCore
final class LibrarySearchSeason21Tests: XCTestCase { func testSearch() { let library = PhotoLibrary(photos: [PhotoItem(title: "Oak", album: "Nature", tags: ["trees"])]); XCTAssertEqual(library.search("missing").count, 0) } }
